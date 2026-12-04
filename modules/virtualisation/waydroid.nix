# Bazzite-style Android container runtime via Waydroid
{
  config,
  lib,
  ...
}:

let
  cfg = config.my.virtualisation.waydroid;
in
{
  config = lib.mkIf cfg.enable {
    virtualisation.waydroid.enable = true;
  };
}
