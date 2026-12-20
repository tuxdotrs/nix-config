{inputs, ...}: {
  flake.modules.homeManager.desktop = {
    config,
    pkgs,
    lib,
    ...
  }: let
    cfg = config.tnix.desktop.mangowm;
  in {
    imports = [
      inputs.mango.hmModules.mango
    ];

    options.tnix.desktop.mangowm = {
      enable = lib.mkEnableOption "Enable MangoWM";

      monitorRule = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [];
      };

      tagRule = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [];
      };
    };

    config = lib.mkIf cfg.enable {
      wayland.windowManager.mango = {
        enable = true;
        settings = {
          # Monitors
          monitor_rule = cfg.monitorRule;

          focus_cross_monitor = 1;
          exchange_cross_monitor = 1;
          drag_tile_to_tile = 1;

          # Keyboard
          repeat_rate = 25;
          repeat_delay = 600;
          numlock_on = 0;
          xkb_rules_layout = "us";

          # Trackpad
          disable_trackpad = 0;
          tap_to_click = 1;
          tap_and_drag = 1;
          drag_lock = 1;
          trackpad_natural_scrolling = 1;
          swipe_min_threshold = 1;

          # Mouse
          mouse_natural_scrolling = 0;
          mouse_accel_profile = 0;

          # Theme
          border_radius = 8;
          no_radius_when_single = 0;
          focused_opacity = 0.9;
          unfocused_opacity = 0.9;

          # Scroller Layout Setting
          scroller_structs = 0;
          scroller_default_proportion = 0.5;
          scroller_ignore_proportion_single = 0;
          scroller_default_proportion_single = 1.0;

          # Master-Stack Layout Setting
          new_is_master = 0;
          default_master_factor = 0.5;
          default_master_count = 1;
          smart_gaps = 0;

          # Overview Setting
          hotarea_size = 10;
          enable_hotarea = 1;
          overview_gap_inner = 15;
          overview_gap_outer = 15;

          # layouts
          tag_rule = cfg.tagRule;

          # Keybindings
          mousebind = [
            "SUPER, btn_left, moveresize, curmove"
            "SUPER, btn_right, moveresize, curresize"
          ];

          gesturebind = [
            "none, right, 3, viewtoleft_have_client"
            "none, up, 3, toggleoverview"
            "none, down, 3, toggleoverview"
          ];

          bindc = [
            # WM
            "SUPER+SHIFT, Space, togglefloating"
            "SUPER+SHIFT, Space, centerwin"
          ];

          bind = [
            # apps
            "SUPER, Return, spawn, wezterm"
            "SUPER, Space, spawn, vicinae toggle"
            "SUPER, D, spawn, discord-phoenix"
            "SUPER, T, spawn, Telegram"
            "SUPER, B, spawn, brave"
            "SUPER, V, spawn, vicinae vicinae://extensions/vicinae/clipboard/history"
            "SUPER+SHIFT, W, spawn, vicinae vicinae://extensions/sovereign/awww-switcher/wpgrid"

            # WM
            "SUPER, Q, killclient"
            "SUPER+SHIFT, R, reload_config"
            "SUPER+SHIFT, F, togglemaximizescreen"

            "ALT, Tab, toggleoverview"
            "ALT+SHIFT, minus, incgaps, -1"
            "ALT+SHIFT, equal, incgaps, 1"
            "ALT+SHIFT, R, togglegaps"
            "SUPER+SHIFT, P, toggleglobal"

            # switch layout
            "SUPER+SHIFT, H, setlayout, tile"
            "SUPER+SHIFT, V, setlayout, vertical_tile"
            "SUPER+SHIFT, S, setlayout, scroller"

            # resize client
            "SUPER+CTRL, Up, resizewin, +0, -50"
            "SUPER+CTRL, Down, resizewin, +0, +50"
            "SUPER+CTRL, Left, resizewin, -50, +0"
            "SUPER+CTRL, Right, resizewin, +50, +0"
            "SUPER+CTRL, Equal, setoption, default_mfact, 0.5"

            # swap client
            "SUPER+SHIFT, Up, exchange_client, up"
            "SUPER+SHIFT, Down, exchange_client, down"
            "SUPER+SHIFT, Left, exchange_client, left"
            "SUPER+SHIFT, Right, exchange_client, right"

            # switch client focus
            "SUPER, Tab, focusstack, next"
            "SUPER, Left, focusdir, left"
            "SUPER, Right, focusdir, right"
            "SUPER, Up, focusdir, up"
            "SUPER, Down, focusdir, down"

            # switch view
            "SUPER, 1, view, 1, 1"
            "SUPER, 2, view, 2, 1"
            "SUPER, 3, view, 3, 1"
            "SUPER, 4, view, 4, 1"
            "SUPER, 5, view, 5, 1"

            # move client to the tag with focus
            "SUPER+SHIFT, 1, tagsilent, 1, 1"
            "SUPER+SHIFT, 2, tagsilent, 2, 1"
            "SUPER+SHIFT, 3, tagsilent, 3, 1"
            "SUPER+SHIFT, 4, tagsilent, 4, 1"
            "SUPER+SHIFT, 5, tagsilent, 5, 1"

            # move client to the tag without focus
            "SUPER+ALT, 1, tag, 1, 1"
            "SUPER+ALT, 2, tag, 2, 1"
            "SUPER+ALT, 3, tag, 3, 1"
            "SUPER+ALT, 4, tag, 4, 1"
            "SUPER+ALT, 5, tag, 5, 1"
          ];

          # Window effect
          blur = 1;
          blur_layer = 0;
          blur_optimized = 1;
          blur_params_num_passes = 2;
          blur_params_radius = 5;
          blur_params_noise = 0.02;
          blur_params_brightness = 0.9;
          blur_params_contrast = 0.9;
          blur_params_saturation = 1.2;

          shadows = 1;
          layer_shadows = 0;
          shadow_only_floating = 1;
          shadows_size = 10;
          shadows_blur = 15;
          shadows_position_x = 0;
          shadows_position_y = 0;
          shadows_color = "0x000000ff";

          # Animation
          animations = 1;
          layer_animations = 1;
          animation_type_open = "slide";
          animation_type_close = "fade";
          animation_fade_in = 1;
          animation_fade_out = 1;
          tag_animation_direction = 0;
          zoom_initial_ratio = 0.3;
          zoom_end_ratio = 0.8;
          fade_in_begin_opacity = 0.5;
          fade_out_begin_opacity = 0.8;

          animation_duration_move = 100;
          animation_duration_open = 100;
          animation_duration_close = 100;
          animation_duration_tag = 200;
          animation_duration_focus = 0;

          animation_curve_open = "0.46, 1.0, 0.29, 1";
          animation_curve_move = "0.46, 1.0, 0.29, 1";
          animation_curve_tag = "0.46, 1.0, 0.29, 1";
          animation_curve_close = "0.08, 0.92, 0, 1";
          animation_curve_focus = "0.46, 1.0, 0.29, 1";
          animation_curve_opacity_fade_out = "0.5, 0.5, 0.5, 0.5";
          animation_curve_opacity_fade_in = "0.46, 1.0, 0.29, 1";

          # Appearance
          border_px = 0;
          gap_inner_horizontal = 10;
          gap_inner_vertical = 10;
          gap_outer_horizontal = 10;
          gap_outer_vertical = 10;

          root_color = "0x201b14ff";
          border_color = "0x444444ff";
          focus_color = "0xc9b890ff";
          maximized_screen_color = "0x89aa61ff";
          urgent_color = "0xad401fff";
          scratchpad_color = "0x516c93ff";
          global_color = "0xb153a7ff";
          overlay_color = "0x14a57cff";

          # Misc
          sync_obj_enable = 1;

          exec_once = [
            "dbus-update-activation-environment --systemd --all; systemctl --user reset-failed && systemctl --user start mango-session.target"
            "awww-daemon"
            "dms run"
          ];
        };
      };

      home.packages = with pkgs; [
        quickshell
        dms-shell
        dgop
      ];
    };
  };
}
