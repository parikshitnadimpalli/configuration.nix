# Full KVM/QEMU + libvirtd + virt-manager virtualization stack
# (Complements quickemu/qemu/spice-gtk/xorriso provided by Ryoku's "vm" optional app)
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.virtualisation.libvirt;
  user = config.my.user.name;
in
{
  config = lib.mkIf cfg.enable {
    virtualisation.libvirtd = {
      enable = true;
      onBoot = "ignore";
      onShutdown = "shutdown";

      qemu = {
        package = pkgs.qemu_kvm;
        runAsRoot = true;
        swtpm.enable = true; # Emulated TPM 2.0 for Windows 11 / Secure Boot guests
        vhostUserPackages = [ pkgs.virtiofsd ]; # High-speed virtiofs host-guest sharing
      };
    };

    virtualisation.spiceUSBRedirection.enable = true;

    # Installs virt-manager and auto-connects to qemu:///system via dconf
    programs.virt-manager.enable = true;

    # Allow VM NAT bridge traffic cleanly through the NixOS firewall
    networking.firewall.trustedInterfaces = [ "virbr0" ];

    users.users.${user}.extraGroups = [
      "libvirtd"
      "kvm"
    ];

    environment.systemPackages = with pkgs; [
      quickgui # GUI companion for quickemu
      virt-viewer
      spice-vdagent
      swtpm
      dnsmasq
    ];
  };
}
