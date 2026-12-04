# Bazzite-style AppImage support: Gear Lever + direct AppImage execution via binfmt
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.bazzite.appimage;
in
{
  config = lib.mkIf cfg.enable {
    programs.appimage = {
      enable = true;
      binfmt = true;
    };

    environment.systemPackages = with pkgs; [
      gearlever
    ];
  };
}
