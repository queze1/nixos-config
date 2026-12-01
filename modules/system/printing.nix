{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.my.printing;
in {
  options.my.printing.enable = lib.mkEnableOption "printing support";

  config = lib.mkIf cfg.enable {
    services.avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
    };

    services.printing = {
      enable = true;
      drivers = [
        pkgs.brgenml1lpr
        pkgs.brgenml1cupswrapper
      ];
    };
  };
}
