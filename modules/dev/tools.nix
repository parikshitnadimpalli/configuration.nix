# Developer environment tooling (direnv/nix-direnv, devenv, Nix & Git tooling)
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.dev.tools;
in
{
  config = lib.mkIf cfg.enable {
    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
      silent = true;
    };

    environment.systemPackages = with pkgs; [
      devenv
      nil
      nixfmt
      deadnix
      git-lfs
    ];
  };
}
