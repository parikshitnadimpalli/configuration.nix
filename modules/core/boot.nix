{
  config,
  lib,
  pkgs,
  ...
}:

let
  bootCfg = config.my.boot;
in
{
  boot = {
    # Latest kernel for best AMD Ryzen AI 7 350 (Krackan Point) & Framework 13 support
    kernelPackages = lib.mkDefault pkgs.linuxPackages_latest;

    consoleLogLevel = 0;

    plymouth = {
      enable = true;
      theme = "bgrt";
    };

    kernelParams = [
      "quiet"
      "splash"
      "rd.systemd.show_status=auto"
      "udev.log_level=0"
    ]
    ++ lib.optional (bootCfg.resumeOffset != null) "resume_offset=${toString bootCfg.resumeOffset}";

    resumeDevice = lib.mkIf (bootCfg.resumeOffset != null) "/dev/mapper/crypted";

    loader = {
      efi.canTouchEfiVariables = true;

      # Lanzaboote replaces systemd-boot when Secure Boot is enabled
      systemd-boot = {
        enable = lib.mkForce (!bootCfg.secureBoot.enable);
        configurationLimit = 10;
      };
    };

    lanzaboote = lib.mkIf bootCfg.secureBoot.enable {
      enable = true;
      pkiBundle = "/var/lib/sbctl";
      configurationLimit = 10;

      # Automatically generates keys on first boot (also enables allowUnsigned
      # so the initial nixos-install succeeds before keys exist on disk).
      autoGenerateKeys.enable = true;

      # Prepares signed EFI auth variables for systemd-boot auto-enrollment.
      # includeFirmwareBuiltinKeys is essential on Framework laptops so vendor
      # firmware updates continue to pass Secure Boot verification.
      autoEnrollKeys = {
        enable = true;
        autoReboot = false;
        includeMicrosoftKeys = true;
        includeFirmwareBuiltinKeys = true;
      };
    };
  };

  # Fast compressed in-RAM swap (higher priority than disk swapfile used for hibernation)
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 50;
    priority = 100;
  };

  systemd.sleep.settings.Sleep = {
    HibernateDelaySec = "30m";
  };

  environment.systemPackages = lib.optionals bootCfg.secureBoot.enable [
    pkgs.sbctl
  ];
}
