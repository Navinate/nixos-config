{ pkgs, config, lib, ... }:
let
  palette = builtins.fromJSON (builtins.readFile "${config.catppuccin.sources.palette}/palette.json");
  colors = lib.mapAttrs (_: v: builtins.substring 1 6 v.hex) palette.${config.catppuccin.flavor}.colors;
  wallpaper = ../assets/totoro.jpg;
in
{
  # =========================================================================
  # Hyprland compositor
  # =========================================================================
  wayland.windowManager.hyprland = {
    enable = true;
    xwayland.enable = true;
    systemd.enable = true;
    # 26.05 default changed to "lua"; pin to hyprlang to keep using
    # the settings = { ... } attrset form below.
    configType = "hyprlang";

    settings = {
      # ---- Vars ----
      "$mod"      = "SUPER";
      "$terminal" = "ghostty";
      "$launcher" = "rofi -show drun";
      "$browser"  = "helium";
      "$files"    = "thunar";

      # ---- Monitor ----
      monitor = [
        "DP-1, 2560x1440@164.983, 0x0, 1, bitdepth, 10"
        "HDMI-A-1, 2560x1440@143.933, 2560x0, 1, bitdepth, 10"
      ];

      # ---- Render / HDR / Color Management ----
      render = {
        cm_enabled = true;
        cm_auto_hdr = 1;
        send_content_type = true;
        use_fp16 = 2; # auto
      };

      quirks = {
        prefer_hdr = 1; # Enable HDR preference for applications
      };

      # ---- Workspace preferences ----
      workspace = [
        "1, monitor:DP-1, default:true, persistent:true"
        "2, monitor:DP-1, persistent:true"
        "3, monitor:DP-1, persistent:true"
        "4, monitor:HDMI-A-1, default:true, persistent:true"
        "5, monitor:HDMI-A-1, persistent:true"
      ];

      # ---- Env vars inside the Hyprland session ----
      env = [
        "XCURSOR_SIZE,24"
        "HYPRCURSOR_SIZE,24"
        "GDK_BACKEND,wayland,x11"
        "QT_QPA_PLATFORM,wayland;xcb"
      ];

      # ---- Autostart ----
      exec-once = [
        "hypridle"
        "wl-paste --watch cliphist store"
        "lxqt-policykit-agent"
        "blueman-applet"
        # Allow root (sudo GUI apps like rpi-imager) to connect to the X display
        "xhost +SI:localuser:root"
        # hyprpaper 0.8.x drops the wallpaper on its first monitor enumeration
        # ("no target") — re-apply once it's up so the wallpaper actually shows.
        ''bash -c 'until hyprctl hyprpaper wallpaper ",${wallpaper}"; do sleep 1; done' ''
      ];

      # ---- Look & feel ----
      animations = {
        enabled = true;
        # Syntax: animation = NAME, ONOFF, SPEED, CURVE
        animation = [
          "windows, 1, 3, default"       # Window open/close/move
          "windowsIn, 1, 3, default, slide"  # Window opening
          "windowsOut, 1, 3, default, slide" # Window closing
          "workspaces, 1, 4, default"      # Workspace switching
          "fade, 1, 2, default"            # Fading elements
          "specialWorkspace, 1, 1.5, default, fade"
        ];
      };

      general = {
        gaps_in            = 4;
        gaps_out           = 4;
        border_size        = 0;
        "col.active_border"   = "rgb(${colors.mauve})";
        "col.inactive_border" = "rgb(${colors.surface0})";
        layout             = "dwindle";
        resize_on_border   = true;
      };

      decoration = {
        rounding = 6;
        blur.enabled   = true;
        shadow.enabled = true;
      };

      input = {
        kb_layout      = "us";
        follow_mouse   = 1;
        sensitivity    = 0;
        touchpad.natural_scroll = true;
      };

      dwindle = {
        preserve_split   = true;
      };

      misc = {
        disable_hyprland_logo    = true;
        disable_splash_rendering = true;
        force_default_wallpaper  = 0;
      };

      # ---- Keybinds ----
      bind =
        [
          # Apps
          "$mod, Return,        exec, $terminal"
          "$mod, B,             exec, $browser"
          "$mod, E,             exec, $files"
          "$mod, Space,         exec, $launcher"
          "$mod, L,             exec, hyprlock"
          "$mod SHIFT, Escape,  exec, missioncenter"
          # Power menu via rofi; hyprshutdown gracefully closes apps before poweroff
          ''$mod CTRL, L, exec, echo -e "lock\nsuspend\nlogout\nreboot\nshutdown" | rofi -dmenu -p "Power" | xargs -I {} sh -c 'case {} in lock) hyprlock;; suspend) systemctl suspend;; logout) hyprctl dispatch exit;; reboot) systemctl reboot;; shutdown) hyprshutdown --post-cmd "systemctl poweroff";; esac' ''
          "$mod, I,             exec, hyprsysteminfo"
          "$mod SHIFT, V,       exec, cliphist list | rofi -dmenu -p \"Clip\" | cliphist decode | wl-copy"
          "$mod, T,             exec, darkman toggle"

          # Screenshots
          "CTRL SHIFT, s,   exec, hyprshot -m region"
          "SHIFT, Print,    exec, hyprshot -m window"
          "CTRL, Print,     exec, hyprshot -m output"

          # Window mgmt
          "$mod, W,            killactive,"
          "$mod, F,            fullscreen,"
          "$mod, V,            togglefloating,"
          "$mod, P,            pseudo,"
          "$mod, J,            layoutmsg, togglesplit"

          # Focus
          "$mod, left,  movefocus, l"
          "$mod, right, movefocus, r"
          "$mod, up,    movefocus, u"
          "$mod, down,  movefocus, d"

          # Move windows
          "$mod SHIFT, left,  movewindow, l"
          "$mod SHIFT, right, movewindow, r"
          "$mod SHIFT, up,    movewindow, u"
          "$mod SHIFT, down,  movewindow, d"

          # Scratchpad
          "$mod, S,       togglespecialworkspace, magic"
          "$mod SHIFT, S, movetoworkspace, special:magic"

          # Volume & brightness
          ", XF86AudioRaiseVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"
          ", XF86AudioLowerVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"
          ", XF86AudioMute,        exec, wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
          ", XF86MonBrightnessUp,   exec, brightnessctl s 5%+"
          ", XF86MonBrightnessDown, exec, brightnessctl s 5%-"
        ]
        # Workspaces 1-9 + move-to
        ++ (builtins.concatLists (builtins.genList (i:
          let n = toString (i + 1); in [
            "$mod, ${n},        workspace,        ${n}"
            "$mod SHIFT, ${n},  movetoworkspace,  ${n}"
          ]
        ) 9));

      bindm = [
        "$mod, mouse:272, movewindow"
        "$mod, mouse:273, resizewindow"
      ];

      # ---- Window rules ----
      # 0.55 window-rule grammar: "effect value, match:prop value" (comma-separated).
      windowrule = [
        "float true, match:class (org.pulseaudio.pavucontrol)"
        "float true, match:class (.blueman-manager-wrapped)"
        "float true, match:class (.missioncenter-wrapped)"
        "float true, match:class (hyprsysteminfo)"
        "float true, match:class (hu.irl.cameractrls)"

        # rofi — Spotlight-style: floating, centered, dimmed backdrop
        "float true, match:class (Rofi)"
        "center true, match:class (Rofi)"
        "dim_around true, match:class (Rofi)"
        "rounding 16, match:class (Rofi)"
        "border_size 0, match:class (Rofi)"
        "animation popin, match:class (Rofi)"
      ];
    };
  };

  # =========================================================================
  # hyprpaper — wallpaper daemon
  # =========================================================================
  # Wallpaper comes from assets/totoro.jpg in this repo — swap that file to
  # change it. Uses an absolute store path; hyprpaper 0.8.x no longer expands ~.
  services.hyprpaper = {
    enable = true;
    settings = {
      preload   = [ "${wallpaper}" ];
      wallpaper = [ ",${wallpaper}" ];
      ipc       = "on";
    };
  };

  # =========================================================================
  # hyprlock — lock screen
  # =========================================================================
  programs.hyprlock = {
    enable = true;
    settings = {
      general = {
        hide_cursor       = true;
        grace             = 2;
        disable_loading_bar = true;
      };

      background = [{
        path        = "screenshot";
        blur_passes = 4;
        blur_size   = 7;
        color       = "rgb(${colors.base})";
      }];

      input-field = [{
        size            = "300, 50";
        position        = "0, -80";
        halign          = "center";
        valign          = "center";
        outer_color     = "rgb(${colors.mauve})";
        inner_color     = "rgb(${colors.surface0})";
        font_color      = "rgb(${colors.text})";
        check_color     = "rgb(${colors.peach})";
        fail_color      = "rgb(${colors.red})";
        placeholder_text = "<i>password</i>";
        fade_on_empty   = false;
      }];

      label = [
        {
          text      = "$TIME";
          font_size = 64;
          color     = "rgb(${colors.text})";
          position  = "0, 120";
          halign    = "center";
          valign    = "center";
        }
      ];
    };
  };

  # =========================================================================
  # hypridle — idle daemon (auto-locks via hyprlock)
  # =========================================================================
  services.hypridle = {
    enable = true;
    settings = {
      general = {
        lock_cmd       = "pidof hyprlock || hyprlock";
        before_sleep_cmd = "loginctl lock-session";
        after_sleep_cmd  = "hyprctl dispatch dpms on";
      };
      listener = [
        { timeout = 300;  on-timeout = "loginctl lock-session"; }
        { timeout = 600;  on-timeout = "hyprctl dispatch dpms off"; on-resume = "hyprctl dispatch dpms on"; }
      ];
    };
  };
}
