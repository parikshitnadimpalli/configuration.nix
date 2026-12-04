# Bazzite gaming tools beyond what Ryoku already provides (gamescope, gamemode, mangohud, openrgb)
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.bazzite.gaming;
in
{
  config = lib.mkIf cfg.enable {
    programs.steam = {
      enable = true;
      remotePlay.openFirewall = true;
      localNetworkGameTransfers.openFirewall = true;
      gamescopeSession.enable = true;
      extraCompatPackages = [ pkgs.proton-ge-bin ];
    };

    programs.gamemode.enable = true;

    programs.gamescope = {
      enable = true;
      capSysNice = true;
    };

    environment.systemPackages = with pkgs; [
      lutris
      heroic
      protonplus
      protonup-qt
      goverlay
      vkbasalt
    ];
  };
}
