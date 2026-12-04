# Bazzite-style Homebrew (Linuxbrew) support on NixOS:
# - Enables nix-ld with common shared libraries so precompiled Linuxbrew bottles run natively
# - Bootstraps Homebrew into /home/linuxbrew/.linuxbrew automatically on first boot or first run
# - Wraps `brew` in a lightweight FHS environment so Homebrew scripts & bottles work cleanly
# - Appends /home/linuxbrew/.linuxbrew/{bin,sbin} to the END of PATH (like Bazzite) so brew
#   never shadows NixOS system binaries
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.bazzite.homebrew;
  user = config.my.user.name;
  brewPrefix = "/home/linuxbrew/.linuxbrew";

  brewFhs = pkgs.buildFHSEnv {
    name = "brew-fhs";
    targetPkgs =
      p: with p; [
        bash
        binutils
        bzip2
        cacert
        coreutils
        curl
        diffutils
        file
        findutils
        gawk
        gcc
        git
        gnumake
        gnugrep
        gnused
        gnutar
        gzip
        libxcrypt
        ncurses
        openssl
        patch
        pkg-config
        procps
        readline
        ruby
        unzip
        util-linux
        which
        xz
        zlib
      ];
    runScript = "bash";
  };

  brewBootstrap = pkgs.writeShellScript "brew-bootstrap" ''
    set -euo pipefail
    PREFIX="${brewPrefix}"
    if [ ! -x "$PREFIX/bin/brew" ]; then
      mkdir -p "$PREFIX"/{bin,etc,include,lib,opt,sbin,share,var,Caskroom,Cellar,Frameworks}
      if [ ! -d "$PREFIX/Homebrew/.git" ]; then
        ${pkgs.git}/bin/git clone --depth=1 https://github.com/Homebrew/brew "$PREFIX/Homebrew"
      fi
      ln -sfn "$PREFIX/Homebrew/bin/brew" "$PREFIX/bin/brew"
    fi
  '';

  brewWrapper = pkgs.writeShellScriptBin "brew" ''
    set -euo pipefail
    if [ ! -x "${brewPrefix}/bin/brew" ]; then
      echo "Bootstrapping Homebrew into ${brewPrefix}..."
      ${brewBootstrap}
    fi
    exec ${brewFhs}/bin/brew-fhs -c 'exec "${brewPrefix}/bin/brew" "$@"' -- "$@"
  '';

  posixShellInit = ''
    if [ -d "${brewPrefix}" ]; then
      export HOMEBREW_PREFIX="${brewPrefix}"
      export HOMEBREW_CELLAR="${brewPrefix}/Cellar"
      export HOMEBREW_REPOSITORY="${brewPrefix}/Homebrew"
      case ":$PATH:" in
        *":${brewPrefix}/bin:"*) ;;
        *) export PATH="$PATH:${brewPrefix}/bin:${brewPrefix}/sbin" ;;
      esac
    fi
  '';
in
{
  config = lib.mkIf cfg.enable {
    # Dynamic linker compatibility for unpatched binaries & Homebrew bottles
    programs.nix-ld = {
      enable = true;
      libraries = with pkgs; [
        acl
        attr
        bzip2
        curl
        dbus
        expat
        fontconfig
        freetype
        glib
        gtk3
        icu
        libffi
        libsodium
        libssh
        libxml2
        ncurses
        openssl
        readline
        sqlite
        stdenv.cc.cc
        systemd
        util-linux
        xz
        zlib
        zstd
      ];
    };

    # Ensure /home/linuxbrew/.linuxbrew exists and is writable by the primary user
    systemd.tmpfiles.rules = [
      "d /home/linuxbrew 0755 ${user} users -"
      "d ${brewPrefix} 0755 ${user} users -"
    ];

    # Automatically bootstrap Homebrew once on first booted network connection (like Bazzite's brew-setup)
    systemd.services.brew-setup = {
      description = "Bootstrap Homebrew (Linuxbrew) into ${brewPrefix}";
      wantedBy = [ "multi-user.target" ];
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
      unitConfig.ConditionPathExists = "!${brewPrefix}/bin/brew";
      serviceConfig = {
        Type = "oneshot";
        User = user;
        Group = "users";
        ExecStart = "${brewBootstrap}";
      };
    };

    environment.systemPackages = [
      brewWrapper
      brewFhs
    ];

    programs.bash.interactiveShellInit = lib.mkAfter posixShellInit;
    programs.zsh.interactiveShellInit = lib.mkAfter posixShellInit;
    programs.fish.interactiveShellInit = lib.mkAfter ''
      if test -d "${brewPrefix}"
        set -gx HOMEBREW_PREFIX "${brewPrefix}"
        set -gx HOMEBREW_CELLAR "${brewPrefix}/Cellar"
        set -gx HOMEBREW_REPOSITORY "${brewPrefix}/Homebrew"
        fish_add_path --append --path "${brewPrefix}/bin" "${brewPrefix}/sbin"
      end
    '';
  };
}
