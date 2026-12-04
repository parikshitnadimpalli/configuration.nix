{ config, ... }:

let
  desktop = config.my.desktop;
in
{
  programs.ryoku = {
    enable = true;
    binaryCache.enable = true;

    defaultCompositor = desktop.compositor;
    browser = desktop.browser;
    shell = desktop.shell;

    updateFlake = "/etc/nixos";
    updateInput = "ryoku";

    optionalApps = [
      "prompt"
      "fastfetch"
      "yazi"
      "cli-tools"
      "git-tools"
      "pavucontrol"
      "songrec"
      "openrgb"
      "upscale"
      "localsend"
      "gamescope"
      "gamemode"
      "mangohud"
      "vm"
      "docker"
      "flatpak"
      "go"
      "pytools"
      "mise"
    ];
  };
}
