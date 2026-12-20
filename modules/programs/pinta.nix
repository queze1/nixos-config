{
  config,
  lib,
  ...
}: let
  cfg = config.my.programs.pinta;
in {
  options.my.programs.pinta.enable = lib.mkEnableOption "Pinta";

  config = lib.mkIf cfg.enable {
    home-manager.sharedModules = [
      ({pkgs, ...}: {
        home.packages = [pkgs.pinta];
      })
    ];
  };
}
