# Google Antigravity suite (CLI, Desktop Hub, IDE, ACP) and supporting sandbox/browser tools
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.dev.antigravity;
in
{
  config = lib.mkIf cfg.enable {
    # Ensure Electron-based Antigravity desktop apps run natively on Wayland
    environment.sessionVariables = {
      NIXOS_OZONE_WL = "1";
    };

    environment.systemPackages = with pkgs; [
      antigravity-cli # Terminal agent client (`agy`)
      antigravity-hub # Antigravity desktop app (`antigravity`)
      antigravity-ide.fhs # Antigravity IDE in FHS env (supports extensions & Playwright Chrome hook)
      antigravity-acp # Agent Client Protocol server (`agy_acp_server`)

      # Runtime helpers for terminal sandboxing and browser automation
      bubblewrap
      socat
      chromium
    ];
  };
}
