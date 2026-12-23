{
  config,
  lib,
  pkgs-unstable,
  ...
}: let
  myCfg = config.my.apps.filebrowser-quantum;
  package = pkgs-unstable.filebrowser-quantum; # use unstable to stay on v2.X

  dataDir = "/var/lib/filebrowser-quantum";
  defaultSource = "${dataDir}/files";
  user = myCfg.user;
  configFile = (pkgs-unstable.formats.yaml {}).generate "filebrowser-quantum.yaml" {
    server = {
      database.path = "${dataDir}/filebrowser.sqlite";
      cacheDir = "${dataDir}/cache";
      sources =
        map (path: {
          inherit path;
          config.defaultEnabled = true;
        })
        (lib.optional myCfg.useDefaultSource defaultSource ++ myCfg.sources);
    };
    http = {
      port = myCfg.port;
      listen = "127.0.0.1";
      externalUrl = "https://${myCfg.domain}";
      trustProxyHeaders = true;
    };
    auth = {
      adminUsername = "admin";
      methods.password = {
        enabled = true;
        minLength = 12;
        signup = false;
      };
    };
  };
in {
  options.my.apps.filebrowser-quantum = {
    enable = lib.mkEnableOption "FileBrowser Quantum";
    user = lib.mkOption {
      type = lib.types.str;
      default = "filebrowser-quantum";
      description = "User running FileBrowser Quantum.";
    };
    sources = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [];
      description = "Directories exposed by FileBrowser Quantum.";
    };
    useDefaultSource = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Whether to expose FileBrowser Quantum's data directory.";
    };
    domain = lib.mkOption {
      type = lib.types.str;
      default = "filebrowser.osipol.uk";
      description = "Domain to host FileBrowser Quantum on.";
    };
    port = lib.mkOption {
      type = lib.types.port;
      default = 8008;
      description = "Port to run FileBrowser Quantum on.";
    };
  };

  config = lib.mkIf myCfg.enable {
    sops.secrets.filebrowser-quantum-env = {
      owner = user;
      group = user;
      mode = "0400";
      restartUnits = ["filebrowser-quantum.service"];
    };

    systemd.services.filebrowser-quantum = {
      description = "FileBrowser Quantum";
      after = ["network.target"];
      wantedBy = ["multi-user.target"];
      path = [pkgs-unstable.ffmpeg];
      preStart = lib.optionalString myCfg.useDefaultSource ''
        mkdir -p ${defaultSource}
      '';
      serviceConfig = {
        ExecStart = "${lib.getExe package} -c ${configFile}";
        EnvironmentFile = config.sops.secrets.filebrowser-quantum-env.path;
        User = user;
        Group = user;
        Restart = "on-failure";

        WorkingDirectory = dataDir;
        ReadWritePaths = myCfg.sources;
        StateDirectory = "filebrowser-quantum";
        StateDirectoryMode = "0700";

        # Hardening
        MemoryDenyWriteExecute = true;
        NoNewPrivileges = true;
        PrivateBPF = true;
        PrivateDevices = true;
        PrivateIPC = true;
        PrivateMounts = true;
        PrivateTmp = true;
        ProtectClock = true;
        ProtectControlGroups = true;
        ProtectHome = true;
        ProtectHostname = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectProc = "noaccess";
        ProcSubset = "pid";
        ProtectSystem = "strict";
        RestrictAddressFamilies = ["AF_INET" "AF_INET6" "AF_UNIX"];
        RestrictNamespaces = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        LockPersonality = true;
        SystemCallArchitectures = "native";
        SystemCallFilter = ["@system-service" "~memfd_create"];
      };
    };

    # Create a system user for FileBrowser
    users.users.${user} = {
      isSystemUser = true;
      group = user;
      home = dataDir;
    };
    users.groups.${user} = {};

    # Preserve FileBrowser data
    my.preservation.extraDirectories = [
      {
        directory = dataDir;
        user = user;
        group = user;
        mode = "0700";
      }
    ];

    # Backup FileBrowser data
    my.restic.extraPaths = [dataDir];

    # Reverse proxy with Tailscale auth
    services.caddy.virtualHosts.${myCfg.domain}.extraConfig = ''
      import cloudflare_dns
      @protected not path /public/* /health
      import tailscale_auth @protected
      reverse_proxy 127.0.0.1:${toString myCfg.port}
    '';
    services.ddclient.domains = [myCfg.domain];

    # Only allow Caddy to access this port
    my.caddy.firewalledPorts = [myCfg.port];
  };
}
