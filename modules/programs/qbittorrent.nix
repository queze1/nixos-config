{
  config,
  lib,
  ...
}: let
  cfg = config.my.programs.qbittorrent;
in {
  options.my.programs.qbittorrent.enable = lib.mkEnableOption "qBittorrent";

  config = lib.mkIf cfg.enable {
    home-manager.sharedModules = [
      ({pkgs, ...}: {
        home.packages = [pkgs.qbittorrent];

        my.home.preservation.extraDirectories = [
          ".config/qBittorrent"
          ".local/share/qBittorrent"
        ];
      })
    ];
  };
}
