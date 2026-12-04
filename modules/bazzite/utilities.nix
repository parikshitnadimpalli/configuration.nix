# Extra Bazzite-parity CLI & GUI utilities not already provided by Ryoku
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.bazzite.utilities;
in
{
  config = lib.mkIf cfg.enable {
    # Tailscale VPN (preinstalled on Bazzite)
    services.tailscale = {
      enable = true;
      useRoutingFeatures = "client";
    };

    environment.systemPackages = with pkgs; [
      just # Task runner (like Bazzite's ujust)
      topgrade # Unified updater (Nix, Flatpak, Brew, Distrobox)
      mission-center # Modern CPU/GPU/Memory system monitor
      nvtop # AMD/GPU terminal monitor
      ripgrep
      jq
      yq-go
      tmux
    ];
  };
}
