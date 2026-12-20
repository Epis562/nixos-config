{ config, ... }:

{
  flake.modules.nixos.niri =
    { pkgs, ... }:
    {
      home-manager.sharedModules = [ config.flake.modules.homeManager.niri ];
      greetd.session = "niri-session";

      programs.niri.enable = true;

      # niri runs X11 apps through xwayland-satellite (which brings Xwayland).
      environment.systemPackages = [ pkgs.xwayland-satellite ];
    };

  # Monitor `output` blocks are host-specific and get appended to this file
  # from hosts/<name>/home.nix. The assembled file is checked with
  # `niri validate` at build time, so a typo fails the rebuild instead of
  # leaving niri on its previous config.
  flake.modules.homeManager.niri =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      file = config.xdg.configFile."niri/config.kdl";

      # niri binds keysyms, and the French number row gives & é " ' ( - è _ ç.
      numberRow = [
        "ampersand"
        "eacute"
        "quotedbl"
        "apostrophe"
        "parenleft"
        "minus"
        "egrave"
        "underscore"
        "ccedilla"
      ];
      # Joined with the binds block's indentation, as interpolated lines
      # after the first one aren't indented.
      workspaceBinds = lib.concatStringsSep "\n    " (
        lib.concatLists (
          lib.imap1 (i: key: [
            "Mod+${key} { focus-workspace ${toString i}; }"
            "Mod+Shift+${key} { move-column-to-workspace ${toString i}; }"
          ]) numberRow
        )
      );
    in
    {
      xdg.configFile."niri/config.kdl".source = lib.mkForce (
        pkgs.writeTextFile {
          name = "niri-config.kdl";
          inherit (file) text;
          checkPhase = "${lib.getExe pkgs.niri} validate -c $target";
        }
      );

      xdg.configFile."niri/config.kdl".text = ''
        spawn-at-startup "noctalia"

        hotkey-overlay {
            skip-at-startup
        }

        prefer-no-csd

        input {
            keyboard {
                xkb {
                    layout "fr"
                }
            }
            touchpad {
                tap
                natural-scroll
            }
            mouse {
                accel-profile "flat"
                accel-speed -0.1
            }
        }

        layout {
            gaps 15
            center-focused-column "never"

            focus-ring {
                width 4
                active-color "#${config.palette.focus}"
            }
        }

        window-rule {
            geometry-corner-radius 12
            clip-to-geometry true
        }

        window-rule {
            match app-id="firefox"
            default-column-width { proportion 0.8; }
        }

        window-rule {
            match app-id="Alacritty"
            draw-border-with-background false
        }

        window-rule {
            match app-id="vesktop"
            default-column-width { proportion 0.6; }
        }

        binds {
            Mod+Q { close-window; }
            Mod+Left  { focus-column-left; }
            Mod+Right { focus-column-right; }
            Mod+Up { focus-window-or-workspace-up; }
            Mod+Down { focus-window-or-workspace-down; }
            Mod+Shift+E { quit; }
            Mod+F { maximize-column; }
            Mod+Shift+F { fullscreen-window; }
            Mod+V { toggle-window-floating; }
            Mod+L { spawn "noctalia" "msg" "session" "lock"; }

            Mod+Space { spawn "fuzzel"; }
            Mod+B { spawn "firefox"; }
            Mod+Return { spawn "alacritty"; }
            Mod+E { spawn "nautilus"; }

            Mod+Shift+Left { move-column-left; }
            Mod+Shift+Right { move-column-right; }
            Mod+Shift+Up { move-window-to-workspace-up; }
            Mod+Shift+Down { move-window-to-workspace-down; }

            Mod+Shift+Ctrl+Right { move-column-to-monitor-right; }
            Mod+Shift+Ctrl+Left { move-column-to-monitor-left; }

            Mod+Shift+S { screenshot; }
            Mod+R { open-overview; }

            ${workspaceBinds}
            Mod+WheelScrollDown cooldown-ms=150 { focus-workspace-down; }
            Mod+WheelScrollUp   cooldown-ms=150 { focus-workspace-up; }

            XF86AudioRaiseVolume  allow-when-locked=true { spawn "wpctl" "set-volume" "@DEFAULT_AUDIO_SINK@" "5%+"; }
            XF86AudioLowerVolume  allow-when-locked=true { spawn "wpctl" "set-volume" "@DEFAULT_AUDIO_SINK@" "5%-"; }
            XF86AudioMute         allow-when-locked=true { spawn "wpctl" "set-mute"   "@DEFAULT_AUDIO_SINK@" "toggle"; }
            XF86AudioMicMute      allow-when-locked=true { spawn "wpctl" "set-mute"   "@DEFAULT_AUDIO_SOURCE@" "toggle"; }

            XF86MonBrightnessUp   allow-when-locked=true { spawn "brightnessctl" "set" "+5%"; }
            XF86MonBrightnessDown allow-when-locked=true { spawn "brightnessctl" "set" "5%-"; }

            XF86AudioPlay         allow-when-locked=true { spawn "playerctl" "play-pause"; }
            XF86AudioNext         allow-when-locked=true { spawn "playerctl" "next"; }
            XF86AudioPrev         allow-when-locked=true { spawn "playerctl" "previous"; }
        }
      '';
    };
}
