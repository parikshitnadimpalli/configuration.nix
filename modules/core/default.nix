{ lib, ... }:

{
  imports = [
    ./boot.nix
    ./nix.nix
    ./system.nix
  ];

  options.my = {
    user = {
      name = lib.mkOption {
        type = lib.types.str;
        default = "parikshit";
        description = "Primary normal user account name.";
      };

      description = lib.mkOption {
        type = lib.types.str;
        default = "Parikshit Nadimpalli";
        description = "Display name for the primary user.";
      };
    };

    boot = {
      secureBoot.enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable Secure Boot signing and auto-enrollment via Lanzaboote.";
      };

      resumeOffset = lib.mkOption {
        type = lib.types.nullOr lib.types.int;
        default = null;
        description = "Btrfs physical swapfile offset from `btrfs inspect-internal map-swapfile -r /swap/swapfile`.";
      };
    };

    desktop = {
      compositor = lib.mkOption {
        type = lib.types.enum [
          "hyprland"
          "niri"
          "mango"
        ];
        default = "hyprland";
        description = "Default Ryoku Wayland compositor preselected at SDDM.";
      };

      browser = lib.mkOption {
        type = lib.types.enum [
          "firefox"
          "chromium"
        ];
        default = "firefox";
        description = "Fallback browser managed by Ryoku.";
      };

      shell = lib.mkOption {
        type = lib.types.enum [
          "fish"
          "zsh"
        ];
        default = "fish";
        description = "Interactive shell configured by Ryoku.";
      };
    };

    bazzite = {
      homebrew.enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable Linuxbrew (/home/linuxbrew) FHS integration and nix-ld support.";
      };

      appimage.enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable Gear Lever and transparent AppImage execution via binfmt.";
      };

      flatpak.enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable declarative Flathub Flatpaks along with Bazaar, Flatseal, and Warehouse.";
      };

      gaming.enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable Bazzite gaming tools (Steam, Proton-GE, Lutris, Heroic, Gamescope, GameMode).";
      };

      utilities.enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable Bazzite-style utilities (just, topgrade, Tailscale, Mission Center, nvtop).";
      };
    };

    virtualisation = {
      libvirt.enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable KVM/QEMU, libvirtd, virt-manager, swtpm, virtiofsd, SPICE USB redirection, and QuickGUI.";
      };

      waydroid.enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable Waydroid Android container support.";
      };
    };

    dev = {
      antigravity.enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable Google Antigravity CLI (agy), Desktop Hub, IDE, ACP server, and sandbox/browser helpers.";
      };

      containers.enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable Docker (ready on boot), Podman, Distrobox, DistroShelf, BoxBuddy, and devcontainer tooling.";
      };

      tools.enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable direnv/nix-direnv, devenv, and Nix/Git developer utilities.";
      };
    };
  };
}
