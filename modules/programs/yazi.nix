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
  options.my.programs.yazi.enable = lib.mkEnableOption "Yazi";

  config = lib.mkIf cfg.enable {
    home-manager.sharedModules = [
      ({config, ...}: let
        cfg = config.xdg.userDirs;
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
              aegisub = [
                {
                  run = ''${lib.getExe pkgs.aegisub} %s'';
                  desc = "Edit subtitles with Aegisub";
                }
              ];
              imv = [
                {
                  run = ''${lib.getExe pkgs.imv} -n %s1 %d1'';
                  block = true;
                  desc = "View image in imv";
                }
              ];
              unrar = [
                {
                  run = ''${lib.getExe pkgs.unrar} x %s1'';
                  block = true;
                  desc = "Extract archive with unrar";
                }
              ];
            } // lib.optionalAttrs pkgs.stdenv.hostPlatform.isx86_64 {
              pinta = [
                {
                  run = ''${lib.getExe pkgs.pinta} %s'';
                  desc = "Edit image with pinta";
                }
              ];
            };
            open = {
              prepend_rules = [
                {
                  url = "*.ass";
                  use = [
                    "aegisub"
                  ];
                }
                {
                  url = "*.rar";
                  use = [
                    "unrar"
                  ];
                }
                {
                  mime = "image/*";
                  use =
                    ["imv"]
                    ++ lib.optional pkgs.stdenv.hostPlatform.isx86_64 "pinta";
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
                  path = cfg.music;
                  desc = "Music";
                }
                {
                  key = "d";
                  path = cfg.download;
                  desc = "Downloads";
                }
                {
                  key = "D";
                  path = cfg.documents;
                  desc = "Documents";
                }
                {
                  key = "p";
                  path = cfg.pictures;
                  desc = "Pictures";
                }
                {
                  key = "v";
                  path = cfg.videos;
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
