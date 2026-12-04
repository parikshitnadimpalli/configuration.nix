# Bazzite-style Flatpak ecosystem: declarative Flathub + Bazaar, Flatseal, and Warehouse
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.bazzite.flatpak;
in
{
  config = lib.mkIf cfg.enable {
    services.flatpak = {
      enable = true;

      remotes = [
        {
          name = "flathub";
          location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
        }
      ];

      # Convergent updates: keep Flatpaks fresh automatically without wiping user-installed ones
      update.auto = {
        enable = true;
        onCalendar = "weekly";
      };

      packages = [
        "com.github.tchx84.Flatseal"
      ];
    };

    environment.systemPackages = with pkgs; [
      bazaar # Bazzite's Flatpak app store
      warehouse # Flatpak management & cleanup GUI
    ];
  };
}
