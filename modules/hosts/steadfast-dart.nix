{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: let
  cfg = config.my.hosts.steadfast-dart;
in {
  options.my.hosts.steadfast-dart.enable =
    lib.mkEnableOption "steadfast-dart host configuration";

  # Newer home server
  config = lib.mkIf cfg.enable {
    my.profiles.home-server.enable = true;

    # Required by apps using OCI containers
    virtualisation.podman.enable = true;

    # Ingress & routing
    my.cloudflared.enable = true;
    my.ddns.enable = true;
    my.tailscaleAuth.enable = true;
    my.caddy = {
      enable = true;
      cloudflareDns.enable = true;
    };

    # Hosted services
    my.apps = {
      autoAssignPorts = true;
      actual.enable = true;
      actual.domain = "old.actual.osipol.uk";
      ark-rp-viz.enable = true;
      forgejo.enable = true;
      forgejo.domain = "old.forgejo.osipol.uk";
      github2forgejo.enable = true;
      music-stack.enable = true;
      navidrome.domain = "old.navidrome.osipol.uk";
      metube.domain = "old.metube.osipol.uk";
      picard.domain = "old.picard.osipol.uk";
      yubal.domain = "old.yubal.osipol.uk";
      open-webui.enable = true;
      open-webui.domain = "old.openwebui.osipol.uk";
      restic-server.enable = true;
      sillytavern.enable = true;
      sillytavern.domain = "old.sillytavern.osipol.uk";
    };

    # To deploy to VPS without building on target
    # colmena apply --nix-option tarball-ttl 0 --config github:queze1/nixos-config --no-build-on-target --on @cloud
    environment.systemPackages = [
      inputs.colmena.packages.${pkgs.stdenv.hostPlatform.system}.colmena
    ];

    my.restic = {
      enable = true;
      snapshotsDir = "/persistent/snapshots";
      extraPaths = [
        "/etc/ssh"
        "/var/lib/nixos"
      ];
      backups.backblaze-b2 = {
        timerConfig = {
          OnCalendar = "daily";
          RandomizedDelaySec = "4h";
          Persistent = true;
        };
      };
      backups.local-server = {
        timerConfig = {
          OnCalendar = "hourly";
          RandomizedDelaySec = "15m";
          Persistent = true;
        };
      };
    };

    networking.hostName = "steadfast-dart";
  };
}
