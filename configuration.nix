{ ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  # Host identity & regional settings
  networking.hostName = "nixos";
  time.timeZone = "Europe/Paris";

  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_IN";
    LC_IDENTIFICATION = "en_IN";
    LC_MEASUREMENT = "en_IN";
    LC_MONETARY = "en_IN";
    LC_NAME = "en_IN";
    LC_NUMERIC = "en_IN";
    LC_PAPER = "en_IN";
    LC_TELEPHONE = "en_IN";
    LC_TIME = "en_IN";
  };

  # Host-level knobs (all desktop, Secure Boot, Bazzite, VM & dev modules live in ./modules)
  my = {
    user = {
      name = "parikshit";
      description = "Parikshit Nadimpalli";
    };

    # After partitioning with Disko, run:
    #   sudo btrfs inspect-internal map-swapfile -r /swap/swapfile
    # and set the printed integer here to enable hibernation.
    boot.resumeOffset = null;

    desktop = {
      compositor = "hyprland"; # "hyprland" | "niri" | "mango"
      browser = "firefox"; # "firefox" | "chromium"
      shell = "fish"; # "fish" | "zsh"
    };
  };

  system.stateVersion = "26.11";
}
