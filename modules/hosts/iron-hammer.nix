{
  config,
  inputs,
  lib,
  ...
}: let
  cfg = config.my.hosts.iron-hammer;
  mainUser = "queze";
in {
  options.my.hosts.iron-hammer.enable =
    lib.mkEnableOption "iron-hammer host configuration";

  config = lib.mkIf cfg.enable {
    my.profiles.pc.enable = true;
    my.printing.enable = true;

    my.syncthing = {
      devices.able-archer = {
        id = "3F67JHW-SU4I4QO-TVDGBLP-XGNJNA3-2FY66HO-QMUPAAI-6SDBCPG-HO7Z2QZ";
        addresses = ["tcp://100.84.92.27:22000"];
      };
      folders = {
        media = {
          id = "media";
          label = "Media";
          path = "/home/queze/Documents/Media";
          devices = ["able-archer"];
        };
        school = {
          id = "school";
          label = "School";
          path = "/home/queze/Documents/School";
          devices = ["able-archer"];
        };
      };
    };

    # Disk configuration
    my.disko = {
      profile = "btrfsEphemeralRoot";
      useFacterDevice = true;
    };
    my.preservation = {
      enable = true;
      users = [mainUser];
    };
    my.btrbk.enable = true;

    # Services
    my.beszel-agent.enable = true;

    # Programs
    my.programs = {
      aegisub.enable = true;
      bitwarden.enable = true;
      direnv.enable = true;
      firefox.enable = true;
      fish.enable = true;
      foot.enable = true;
      foliate.enable = true;
      git.enable = true;
      imv.enable = true;
      kdenlive.enable = true;
      llmTools.enable = true;
      nvf.enable = true;
      obs.enable = true;
      obsidian.enable = true;
      steam = {
        enable = true;
        creamlinux.enable = true;
      };
      vesktop.enable = true;
      yazi.enable = true;
    };

    # Backups
    my.restic = {
      enable = true;
      snapshotsDir = "/persistent/snapshots";
      extraPaths = [
        "/home/${mainUser}/.local/share/Paradox Interactive/Europa Universalis IV/save games"
        "/home/${mainUser}/.local/share/Paradox Interactive/Europa Universalis IV/Screenshots"
      ];
      backups = {
        backblaze-b2 = {
          timerConfig = {
            OnCalendar = "daily";
            RandomizedDelaySec = "4h";
            Persistent = true;
          };
        };
        steadfast-defender = {
          timerConfig = {
            OnCalendar = "hourly";
            RandomizedDelaySec = "15m";
            Persistent = true;
          };
        };
        steadfast-dart = {
          timerConfig = {
            OnCalendar = "hourly";
            RandomizedDelaySec = "15m";
            Persistent = true;
          };
        };
      };
    };

    networking.hostName = "iron-hammer";
    hardware.facter.reportPath = "${inputs.secrets}/facter/iron-hammer.json";
    system.stateVersion = "26.11";
  };
}
