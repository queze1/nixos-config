{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: let
  cfg = config.my.programs.yazi;

  # Broke on commit beb1969b271e (04/10/2026 flake update)
  # Maybe file an issue on upstream?
  clipboard-jh = pkgs.clipboard-jh.overrideAttrs (old: {
    postPatch =
      (old.postPatch or "")
      + ''
        sed -i '1i #include <climits>' src/cbwayland/src/fd.cpp
      '';
  });
in {
  options.my.programs.yazi = {
    enable = lib.mkEnableOption "Yazi";
    openers = {
      imv.enable = lib.mkEnableOption "imv opener";
      pinta.enable = lib.mkEnableOption "pinta opener";
      unrar.enable = lib.mkEnableOption "unrar opener";
    };
  };

  config = lib.mkIf cfg.enable {
    home-manager.sharedModules = [
      ({config, ...}: let
        userDirs = config.xdg.userDirs;
      in {
        home.packages = [
          clipboard-jh # used by system-clipboard
        ];

        programs.yazi = {
          enable = true;
          shellWrapperName = "y";

          settings = {
            mgr.sort_by = "natural";
            opener = {
              imv = lib.optionals cfg.openers.imv.enable [
                {
                  run = ''${lib.getExe pkgs.imv} -n %s1 %d1'';
                  block = true;
                  desc = "View image in imv";
                }
              ];
              pinta = lib.optionals cfg.openers.pinta.enable [
                {
                  run = ''${lib.getExe pkgs.pinta} %s'';
                  desc = "Edit image with pinta";
                }
              ];
              unrar = lib.optionals cfg.openers.unrar.enable [
                {
                  run = ''${lib.getExe pkgs.unrar} x %s1'';
                  block = true;
                  desc = "Extract archive with unrar";
                }
              ];
            };
            open = {
              prepend_rules = [
                {
                  url = "*.rar";
                  use = lib.optionals cfg.openers.unrar.enable ["unrar"];
                }
                {
                  mime = "image/*";
                  use =
                    lib.optionals cfg.openers.imv.enable ["imv"]
                    ++ lib.optionals cfg.openers.pinta.enable ["pinta"];
                }
              ];
            };
          };

          plugins.bunny = "${inputs.bunny-yazi}";
          plugins.system-clipboard = "${inputs.system-clipboard-yazi}";
          initLua = let
            setupConfig = lib.generators.toLua {} {
              hops = [
                {
                  key = "/";
                  path = "/";
                }
                {
                  key = "t";
                  path = "/tmp";
                }
                {
                  key = "n";
                  path = "/nix/store";
                  desc = "Nix store";
                }
                {
                  key = "~";
                  path = "~";
                }
                {
                  key = "c";
                  path = "~/.config";
                  desc = "Config files";
                }
                {
                  key = ["l" "s"];
                  path = "~/.local/share";
                  desc = "Local share";
                }
                {
                  key = ["l" "b"];
                  path = "~/.local/bin";
                  desc = "Local bin";
                }
                {
                  key = ["l" "t"];
                  path = "~/.local/state";
                  desc = "Local state";
                }
                {
                  key = "C";
                  path = "~/Coding";
                  desc = "Coding";
                }
                {
                  key = "N";
                  path = "~/etc/nixos";
                  desc = "NixOS config";
                }
                {
                  key = "m";
                  path = userDirs.music;
                  desc = "Music";
                }
                {
                  key = "d";
                  path = userDirs.download;
                  desc = "Downloads";
                }
                {
                  key = "D";
                  path = userDirs.documents;
                  desc = "Documents";
                }
                {
                  key = "p";
                  path = userDirs.pictures;
                  desc = "Pictures";
                }
                {
                  key = "v";
                  path = userDirs.videos;
                  desc = "Videos";
                }
                {
                  key = "o";
                  path = "~/Documents/obsidian";
                  desc = "Obsidian vault";
                }
                {
                  key = "M";
                  path = "~/Documents/Media";
                  desc = "Media";
                }
                {
                  key = "s";
                  path = "~/Documents/School";
                  desc = "School";
                }
              ];
              desc_strategy = "path"; # If desc isn't present, use "path" or "filename", default is "path"
              ephemeral = true; # Enable ephemeral hops, default is true
              tabs = true; # Enable tab hops, default is true
              notify = false; # Notify after hopping, default is false
              fuzzy_cmd = "fzf"; # Fuzzy searching command, default is "fzf"
            };
          in ''
            require("bunny"):setup(${setupConfig})
          '';

          keymap.mgr.prepend_keymap = [
            {
              on = ";";
              run = "plugin bunny";
              desc = "Start bunny.yazi";
            }
            {
              on = ["T"];
              run = "shell 'xdg-terminal-exec' --orphan";
              desc = "Open terminal in current directory";
            }
            {
              on = "<C-y>";
              run = "plugin system-clipboard";
              desc = "Copy to system clipboard";
            }
          ];
        };
      })
    ];
  };
}
