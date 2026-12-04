# Framework Laptop 13 (AMD Ryzen AI 7 350 / AI 300 Series) hardware integration.
# Upstream nixos-hardware's `framework-amd-ai-300-series` module is imported in
# flake.nix and already configures amdgpu, amd-pstate, PSR workaround, fwupd,
# fprintd, framework-tool, framework-laptop-kmod, power-profiles-daemon, IIO
# sensors, and phantom ACP module blacklisting.
{
  lib,
  pkgs,
  ...
}:

{
  hardware = {
    enableRedistributableFirmware = true;
    cpu.amd.updateMicrocode = lib.mkDefault true;

    graphics = {
      enable = true;
      enable32Bit = true;
    };

    # Uncomment to enable PipeWire speaker DSP tuning for Framework 13 speakers:
    # framework.laptop13.audioEnhancement.enable = true;
  };

  # Periodic TRIM for NVMe SSD longevity
  services.fstrim.enable = true;

  # TPM 2.0 support (useful with Lanzaboote Secure Boot & optional LUKS TPM2 unlock)
  security.tpm2 = {
    enable = true;
    pkcs11.enable = true;
    tctiEnvironment.enable = true;
  };

  environment.systemPackages = with pkgs; [
    tpm2-tools
    fw-ectool
  ];
}
