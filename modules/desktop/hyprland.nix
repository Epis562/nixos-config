{ config, ... }:

{
  flake.modules.nixos.hyprland = {
    home-manager.sharedModules = [ config.flake.modules.homeManager.hyprland ];
    greetd.session = "uwsm start hyprland-uwsm.desktop";

    programs.hyprland = {
      enable = true;
      withUWSM = true;
      xwayland.enable = true;
    };

    # The hyprland portal (screencast, screenshots) is added by
    # programs.hyprland; GTK handles the rest.
    xdg.portal.config.hyprland.default = [
      "hyprland"
      "gtk"
    ];

    # Virtio GPUs have no usable hardware cursor.
    virtualisation.vmVariant.home-manager.sharedModules = [
      {
        wayland.windowManager.hyprland.extraConfig = ''
          hl.config({ cursor = { no_hardware_cursors = true } })
        '';
      }
    ];
  };

  # Monitor rules are host-specific and get appended to this config from
  # hosts/<name>/home.nix.
  flake.modules.homeManager.hyprland =
    { config, pkgs, ... }:
    let
      p = config.palette;
    in
    {
      home.packages = [ pkgs.grimblast ];

      # Apps started from the launcher also get their own UWSM scope.
      programs.fuzzel.settings.main.launch-prefix = "uwsm app --";

      wayland.windowManager.hyprland = {
        enable = true;
        # Both come from the NixOS module.
        package = null;
        portalPackage = null;
        configType = "lua";
        # UWSM already manages the systemd session.
        systemd.enable = false;

        extraConfig = ''
          local mainMod = "SUPER"

          -- UWSM forwards these from Hyprland's environment to every app.
          hl.env("XCURSOR_THEME", "${config.home.pointerCursor.name}")
          hl.env("XCURSOR_SIZE",  "${toString config.home.pointerCursor.size}")

          -- Under UWSM, apps are started with `uwsm app --` so each one gets its
          -- own systemd scope instead of living in Hyprland's.
          hl.on("hyprland.start", function()
              hl.exec_cmd("uwsm app -- noctalia")
          end)

          hl.config({
              general = {
                  gaps_in     = 5,
                  gaps_out    = 10,
                  border_size = 3,
                  col = {
                      active_border   = { colors = { "rgba(${p.primary}ff)", "rgba(${p.secondary}ff)" }, angle = 45 },
                      inactive_border = "rgba(${p.surface}aa)",
                  },
                  layout = "dwindle",
              },

              decoration = {
                  rounding = 12,
              },

              dwindle = {
                  preserve_split = true,
              },

              -- Fullscreen apps skip compositing for lower latency.
              render = {
                  direct_scanout = 2,
              },

              misc = {
                  force_default_wallpaper = 0,
                  disable_hyprland_logo   = true,
              },

              input = {
                  kb_layout     = "fr",
                  follow_mouse  = 1,
                  accel_profile = "flat",
                  sensitivity   = -0.1,
                  repeat_delay  = 400,
              },
          })

          -- Every animation inherits from global; the default speed is 8 (800ms).
          hl.animation({ leaf = "global", enabled = true, speed = 5, bezier = "default" })

          hl.window_rule({
              name  = "suppress-maximize-events",
              match = { class = ".*" },
              suppress_event = "maximize",
          })

          hl.window_rule({
              name  = "fix-xwayland-drags",
              match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
              no_focus = true,
          })

          hl.window_rule({
              name  = "steam-float-dialogs",
              match = { class = "^steam$", title = "negative:^Steam$" },
              float = true,
          })

          hl.bind(mainMod .. " + Q",         hl.dsp.window.close())
          -- `uwsm stop` tears the whole session down cleanly.
          hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exec_cmd("uwsm stop"))
          hl.bind(mainMod .. " + F",         hl.dsp.window.fullscreen({ mode = "maximized" }))
          hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
          hl.bind(mainMod .. " + V",         hl.dsp.window.float({ action = "toggle" }))
          -- Resets the focused split back to 50/50.
          hl.bind(mainMod .. " + R",         hl.dsp.layout("splitratio 1 exact"))
          hl.bind(mainMod .. " + L",         hl.dsp.exec_cmd("noctalia msg session lock"))

          hl.bind(mainMod .. " + SPACE",  hl.dsp.exec_cmd("fuzzel"))
          hl.bind(mainMod .. " + B",      hl.dsp.exec_cmd("uwsm app -- firefox"))
          hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd("uwsm app -- alacritty"))
          hl.bind(mainMod .. " + E",      hl.dsp.exec_cmd("uwsm app -- nautilus"))

          hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("grimblast --notify copysave area"))

          for _, dir in ipairs({ "left", "right", "up", "down" }) do
              hl.bind(mainMod .. " + " .. dir,           hl.dsp.focus({ direction = dir }))
              hl.bind(mainMod .. " + SHIFT + " .. dir,   hl.dsp.window.move({ direction = dir }))
          end

          -- Number row by keycode, so it works with the AZERTY layout.
          for i = 1, 10 do
              local key = "code:" .. (i + 9)
              hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
              hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
          end

          hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
          hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))
          hl.bind(mainMod .. " + mouse:272",  hl.dsp.window.drag(),   { mouse = true })
          hl.bind(mainMod .. " + mouse:273",  hl.dsp.window.resize(), { mouse = true })

          hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"),    { locked = true, repeating = true })
          hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),    { locked = true, repeating = true })
          hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),   { locked = true })
          hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })
          hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl set +5%"),                        { locked = true, repeating = true })
          hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"),                        { locked = true, repeating = true })
          hl.bind("XF86AudioPlay",         hl.dsp.exec_cmd("playerctl play-pause"),                         { locked = true })
          hl.bind("XF86AudioNext",         hl.dsp.exec_cmd("playerctl next"),                               { locked = true })
          hl.bind("XF86AudioPrev",         hl.dsp.exec_cmd("playerctl previous"),                           { locked = true })
        '';
      };
    };
}
