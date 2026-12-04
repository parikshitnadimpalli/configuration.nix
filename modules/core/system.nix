{
  config,
  lib,
  pkgs,
  ...
}:

let
  user = config.my.user;
in
{
  networking.networkmanager.enable = lib.mkDefault true;

  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Printing & local network mDNS discovery
  services.printing.enable = true;
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  users.users.${user.name} = {
    isNormalUser = true;
    description = user.description;
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "audio"
      "input"
    ];
  };

  environment.systemPackages = with pkgs; [
    vim
    wget
    curl
    git
    gh
    unzip
    p7zip
    pciutils
    usbutils
    wl-clipboard
  ];
}
