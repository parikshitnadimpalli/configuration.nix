# Container & dev environment stack: Docker (active on boot), Podman, Distrobox + GUIs
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.dev.containers;
  user = config.my.user.name;
in
{
  config = lib.mkIf cfg.enable {
    # Override Ryoku's lazy-start default so Docker dev environments work immediately after boot
    virtualisation.docker = {
      enable = true;
      enableOnBoot = true;
      autoPrune = {
        enable = true;
        dates = "weekly";
      };
    };

    # Rootless Podman for Distrobox & OCI containers (coexists with Docker via dockerCompat = false)
    virtualisation.containers.enable = true;
    virtualisation.podman = {
      enable = true;
      dockerCompat = false;
      defaultNetwork.settings.dns_enabled = true;
      autoPrune = {
        enable = true;
        dates = "weekly";
      };
    };

    users.users.${user}.extraGroups = [ "docker" ];

    environment.systemPackages = with pkgs; [
      docker-compose
      lazydocker
      devcontainer
      podman-compose
      podman-desktop
      distrobox
      distroshelf # Bazzite's modern Distrobox GUI
      boxbuddy # Lightweight Distrobox GUI
    ];
  };
}
