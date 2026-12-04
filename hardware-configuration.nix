# Default bare-metal hardware configuration for Framework Laptop 13 (AMD Ryzen AI 7 350).
# Disko declaratively owns filesystems, LUKS, and swapDevices via ./disko.nix.
#
# During installation, you may optionally regenerate this file without filesystems:
#   nixos-generate-config --no-filesystems --root /mnt --show-hardware-config > hardware-configuration.nix
{
  lib,
  modulesPath,
  ...
}:

{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  boot.initrd.availableKernelModules = [
    "nvme"
    "xhci_pci"
    "thunderbolt"
    "usb_storage"
    "usbhid"
    "sd_mod"
  ];
  boot.initrd.kernelModules = [ "amdgpu" ];
  boot.kernelModules = [ "kvm-amd" ];
  boot.extraModulePackages = [ ];

  networking.useDHCP = lib.mkDefault true;

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
