{ pkgs, ... }:

let
  umbrielConfig = (pkgs.formats.toml { }).generate "umbriel-config.toml" {
    # DMS writes layout/cursor fragments; include them so DMS Settings can
    # apply those changes. The keys they own are intentionally not duplicated
    # below (the main file is applied last and would shadow the fragments).
    # Host-specific output settings live in the optional output file so zz2
    # can pin its panel's scale/mode without leaking that config into zz.
    include.optional.files = [
      "~/.config/umbriel/output.toml"
      "~/.config/umbriel/dms/layout.toml"
      "~/.config/umbriel/dms/cursor.toml"
    ];

    general = {
      autostart = [
        "wl-clip-persist --clipboard regular"
        # Noctalia shell, kept commented while using Dux Shell:
        # "noctalia"
        # Start Dux Shell via systemd. Its user unit is bound to
        # umbriel-session.target; this fallback covers a stale target after
        # re-login with a lingering user manager.
        "systemctl --user start dms.service"
      ];
      show_cheatsheet = false;
    };

    environment = {
      ELECTRON_OZONE_PLATFORM_HINT = "auto";
    };

    # Keep compositor animations enabled (niri parity work had disabled them).
    # Layer animations stay at their default (off) per Noctalia guidance.
    animation.enabled = true;

    input = {
      keyboard = {
        layout = "us";
        options = "numpad:mac";
        numlock_toggle = true;
      };

      touchpad = {
        enabled = true;
        tap = true;
        natural_scroll = true;
        left_handed = false;
        disable_while_typing = true;
        disable_on_external_mouse = false;
        accel_profile = "adaptive";
        tap_and_drag = true;
        drag_lock = "off";
      };

      focus = {
        follows_mouse = "sloppy";
        follows_mouse_max_scroll = 0.0;
      };

      # Cursor is controlled by DMS via dms/cursor.toml, kept commented so
      # changing it in DMS Settings takes effect:
      # cursor = {
      #   theme = "phinger-cursors-light";
      #   size = 24;
      # };
    };

    appearance = {
      prefer_no_csd = true;
      # border_width/corner_radius are controlled by DMS via dms/layout.toml;
      # keep them commented so DMS Settings can change them:
      # border_width = 2;
      # corner_radius = 10;

      blur = {
        enabled = true;
        optimized = true;
        passes = 2;
        # DMS manages the blur radius through dms/layout.toml:
        # radius = 3;
        noise = 0.02;
        brightness = 0.9;
        contrast = 0.9;
        saturation = 1.1;
      };
    };

    layout = {
      mode = "scrolling";
      # Gap is controlled by DMS via dms/layout.toml:
      # gap = 16;
      extent_presets = [
        0.33333
        0.5
        0.66667
      ];
      scrolling.default_extent_fraction = 0.5;
      scrolling.center_focused = "never";
    };

    keybinds = {
      # System
      "Mod+Shift+Slash" = "cheatsheet-toggle";
      "Mod+Escape" = {
        action = "shortcuts-inhibit-toggle";
        allow_when_inhibited = true;
        repeat = false;
      };
      "Mod+Shift+E" = "session-quit skip-confirmation";
      # Mod+Shift+P (niri power-off-monitors) is not bound: Umbriel 1.1.0 does
      # not expose wlr-output-power-management and has no equivalent action.
      "Mod+Alt+L" = "spawn dms ipc call lock lock";
      # Layout switches for the focused workspace. Earlier niri config used
      # scrolling only; master is now available per workspace.
      "Mod+Alt+M" = "workspace-set-layout master";
      "Mod+Alt+S" = "workspace-set-layout scrolling";

      # Applications
      "Mod+Return" = {
        action = "spawn alacritty";
        repeat = false;
      };
      "Mod+E" = {
        action = "spawn zeditor";
        repeat = false;
      };

      # Dux Shell IPC (Noctalia shell binds are commented out with the shell)
      "Mod+Space" = {
        action = "spawn dms ipc call spotlight toggle";
        repeat = false;
      };
      "Mod+V" = {
        action = "spawn dms ipc call clipboard toggle";
        repeat = false;
      };
      "Mod+M" = {
        action = "spawn dms ipc call processlist toggle";
        repeat = false;
      };
      "Mod+Comma" = {
        action = "spawn dms ipc call settings toggle";
        repeat = false;
      };
      "Mod+N" = {
        action = "spawn dms ipc call notifications toggle";
        repeat = false;
      };
      "Mod+Y" = {
        action = "spawn dms ipc call dankdash wallpaper";
        repeat = false;
      };
      "Mod+Shift+N" = {
        action = "spawn dms ipc call notepad toggle";
        repeat = false;
      };
      "Ctrl+Alt+Delete" = {
        action = "spawn dms ipc call processlist toggle";
        repeat = false;
      };

      # Media
      "XF86AudioPlay" = {
        action = "spawn playerctl play-pause";
        allow_when_locked = true;
        repeat = false;
      };
      "XF86AudioStop" = {
        action = "spawn playerctl stop";
        allow_when_locked = true;
        repeat = false;
      };
      "XF86AudioPrev" = {
        action = "spawn playerctl previous";
        allow_when_locked = true;
      };
      "XF86AudioNext" = {
        action = "spawn playerctl next";
        allow_when_locked = true;
      };

      # Window management
      "Mod+O" = {
        action = "overview-toggle";
        repeat = false;
      };
      # Umbriel 1.1.0 has no window-switcher overlay/hold action yet.
      # Cycle focus natively; replace with window-switcher-hold after an
      # Umbriel upgrade that adds it.
      "Alt+Tab" = {
        action = "window-focus-next";
        repeat = false;
      };
      "Alt+Shift+Tab" = {
        action = "window-focus-previous";
        repeat = false;
      };
      "Mod+Q" = {
        action = "window-close";
        repeat = false;
      };
      "Mod+Left" = "window-focus-left";
      "Mod+Down" = "workspace-next";
      "Mod+Up" = "workspace-previous";
      "Mod+Right" = "window-focus-right";
      "Mod+H" = "window-focus-left";
      "Mod+J" = "workspace-next";
      "Mod+K" = "workspace-previous";
      "Mod+L" = "window-focus-right";

      # Move windows / columns
      "Mod+Ctrl+Left" = "column-move-left";
      "Mod+Ctrl+Down" = "column-move-to-workspace-next";
      "Mod+Ctrl+Up" = "column-move-to-workspace-previous";
      "Mod+Ctrl+Right" = "column-move-right";
      "Mod+Ctrl+H" = "column-move-left";
      "Mod+Ctrl+J" = "column-move-to-workspace-next";
      "Mod+Ctrl+K" = "column-move-to-workspace-previous";
      "Mod+Ctrl+L" = "column-move-right";
      "Mod+Home" = "column-focus-first";
      "Mod+End" = "column-focus-last";
      "Mod+Ctrl+Home" = "column-move-to-first";
      "Mod+Ctrl+End" = "column-move-to-last";

      # Monitors
      "Mod+Shift+Left" = "output-focus-left";
      "Mod+Shift+Down" = "output-focus-down";
      "Mod+Shift+Up" = "output-focus-up";
      "Mod+Shift+Right" = "output-focus-right";
      "Mod+Shift+H" = "output-focus-left";
      "Mod+Shift+J" = "output-focus-down";
      "Mod+Shift+K" = "output-focus-up";
      "Mod+Shift+L" = "output-focus-right";
      "Mod+Shift+Ctrl+Left" = "column-move-to-output-left";
      "Mod+Shift+Ctrl+Down" = "column-move-to-output-down";
      "Mod+Shift+Ctrl+Up" = "column-move-to-output-up";
      "Mod+Shift+Ctrl+Right" = "column-move-to-output-right";
      "Mod+Shift+Ctrl+H" = "column-move-to-output-left";
      "Mod+Shift+Ctrl+J" = "column-move-to-output-down";
      "Mod+Shift+Ctrl+K" = "column-move-to-output-up";
      "Mod+Shift+Ctrl+L" = "column-move-to-output-right";

      # Workspaces
      "Mod+Page_Down" = "workspace-next";
      "Mod+Page_Up" = "workspace-previous";
      "Mod+Ctrl+Page_Down" = "column-move-to-workspace-next";
      "Mod+Ctrl+Page_Up" = "column-move-to-workspace-previous";
      "Mod+Ctrl+U" = "column-move-to-workspace-next";
      "Mod+Ctrl+I" = "column-move-to-workspace-previous";
      "Mod+Shift+Page_Down" = "workspace-move-down";
      "Mod+Shift+Page_Up" = "workspace-move-up";
      "Mod+Shift+U" = "workspace-move-down";
      "Mod+Shift+I" = "workspace-move-up";

      # Workspace numbers
      "Mod+1" = "workspace-switch --index 1";
      "Mod+2" = "workspace-switch --index 2";
      "Mod+3" = "workspace-switch --index 3";
      "Mod+4" = "workspace-switch --index 4";
      "Mod+5" = "workspace-switch --index 5";
      "Mod+6" = "workspace-switch --index 6";
      "Mod+7" = "workspace-switch --index 7";
      "Mod+8" = "workspace-switch --index 8";
      "Mod+9" = "workspace-switch --index 9";
      "Mod+Ctrl+1" = "column-move-to-workspace --index 1";
      "Mod+Ctrl+2" = "column-move-to-workspace --index 2";
      "Mod+Ctrl+3" = "column-move-to-workspace --index 3";
      "Mod+Ctrl+4" = "column-move-to-workspace --index 4";
      "Mod+Ctrl+5" = "column-move-to-workspace --index 5";
      "Mod+Ctrl+6" = "column-move-to-workspace --index 6";
      "Mod+Ctrl+7" = "column-move-to-workspace --index 7";
      "Mod+Ctrl+8" = "column-move-to-workspace --index 8";
      "Mod+Ctrl+9" = "column-move-to-workspace --index 9";

      # Mouse wheel
      "Mod+WheelDown" = {
        action = "workspace-next";
        cooldown_ms = 150;
      };
      "Mod+WheelUp" = {
        action = "workspace-previous";
        cooldown_ms = 150;
      };
      "Mod+Ctrl+WheelDown" = {
        action = "column-move-to-workspace-next";
        cooldown_ms = 150;
      };
      "Mod+Ctrl+WheelUp" = {
        action = "column-move-to-workspace-previous";
        cooldown_ms = 150;
      };
      "Mod+WheelRight" = "window-focus-right";
      "Mod+WheelLeft" = "window-focus-left";
      "Mod+Ctrl+WheelRight" = "column-move-right";
      "Mod+Ctrl+WheelLeft" = "column-move-left";
      "Mod+Shift+WheelDown" = "window-focus-right";
      "Mod+Shift+WheelUp" = "window-focus-left";
      "Mod+Ctrl+Shift+WheelDown" = "column-move-right";
      "Mod+Ctrl+Shift+WheelUp" = "column-move-left";

      # Window sizing
      "Mod+BracketLeft" = "window-consume-or-expel-left";
      "Mod+BracketRight" = "window-consume-or-expel-right";
      "Mod+Semicolon" = "window-consume-left";
      "Mod+Period" = "window-consume-or-expel-right";
      "Mod+R" = "window-cycle-primary-extent";
      "Mod+Shift+R" = "window-cycle-secondary-extent";
      "Mod+Ctrl+R" = "window-set-secondary-extent 1.0";
      "Mod+F" = "window-toggle-maximize";
      "Mod+Shift+F" = "window-toggle-fullscreen";
      "Mod+Ctrl+F" = "window-set-primary-extent 1.0";
      "Mod+C" = "column-center";
      "Mod+Ctrl+C" = "column-center";
      "Mod+Minus" = "window-modify-primary-extent -0.1";
      "Mod+Equal" = "window-modify-primary-extent +0.1";
      "Mod+Shift+Minus" = "window-modify-secondary-extent -0.1";
      "Mod+Shift+Equal" = "window-modify-secondary-extent +0.1";

      # Window modes
      "Mod+B" = "window-toggle-floating";
      "Mod+Shift+B" = "window-focus-switch-floating";
      "Mod+W" = "column-toggle-tabbed";

      # Screenshots via Dux Shell (Umbriel 1.1.0 has no built-in screenshot
      # actions yet).
      "Print" = "spawn dms screenshot";
      "Ctrl+Print" = "spawn dms screenshot full";
      "Alt+Print" = "spawn dms screenshot window";
      "Shift+Print" = "spawn dms screenshot all";

      # Volume, microphone and brightness through Dux Shell.
      "XF86AudioRaiseVolume" = {
        action = "spawn dms ipc call audio increment 3";
        allow_when_locked = true;
      };
      "XF86AudioLowerVolume" = {
        action = "spawn dms ipc call audio decrement 3";
        allow_when_locked = true;
      };
      "XF86AudioMute" = {
        action = "spawn dms ipc call audio mute";
        allow_when_locked = true;
        repeat = false;
      };
      "XF86AudioMicMute" = {
        action = "spawn dms ipc call audio micmute";
        allow_when_locked = true;
        repeat = false;
      };
      "XF86MonBrightnessUp" = {
        action = "spawn dms ipc call brightness increment 5 \"\"";
        allow_when_locked = true;
      };
      "XF86MonBrightnessDown" = {
        action = "spawn dms ipc call brightness decrement 5 \"\"";
        allow_when_locked = true;
      };
    };

    window_rule = [
      # Blur windows (matches Noctalia's recommended Umbriel settings) and
      # preserve niri's open-maximized behavior.
      {
        blur = true;
        default_maximize = true;
        # Focus-ring colors from the old niri config.
        border_color_focused = "#7fc8ff";
        border_color_unfocused = "#505050";
      }

      # Noctalia's settings and compositor helper windows, commented while
      # using Dux Shell:
      # {
      #   match.app_id = "^dev.noctalia.Noctalia$";
      #   default_floating = true;
      #   default_floating_size_px = {
      #     width = 1020;
      #     height = 900;
      #   };
      #   default_maximize = false;
      # }
      # {
      #   match.app_id = "^dev.noctalia.UmbrielSharePicker$";
      #   default_floating = true;
      #   default_floating_size_px = {
      #     width = 800;
      #     height = 600;
      #   };
      # }
      # {
      #   match.app_id = "^dev.noctalia.UmbrielShortcuts$";
      #   default_floating = true;
      #   default_floating_size_px = {
      #     width = 940;
      #     height = 640;
      #   };
      # }

      # DMS/Dux Shell windows (from the old DMS-generated niri rules).
      {
        match.app_id = "^com\\.vital\\.app$";
        default_floating = true;
      }
      {
        match.app_id = "^(dev\\.duxlabs\\.shell|com\\.danklinux\\.dms)$";
        default_floating = true;
        default_maximize = false;
        opacity = 1.0;
      }
      {
        match.title = "^(Picture-in-Picture|Picture in picture)$";
        default_floating = true;
        default_maximize = false;
        default_position = {
          x = 20;
          y = 20;
          anchor = "bottom_right";
        };
      }

      # Teams and Evolution open on the second workspace (the old "mail" slot).
      {
        match = {
          at_startup = true;
          title = ".*Teams.*";
        };
        default_workspace = 2;
        default_focused = false;
      }
      {
        match.app_id = "^teams-for-linux$";
        default_workspace = 2;
        default_focused = false;
      }
      {
        match.app_id = [
          "^evolution$"
          "^org\\.gnome\\.Evolution$"
        ];
        default_workspace = 2;
        default_focused = false;
      }
    ];

    # Noctalia layer blur rules, kept commented while using Dux Shell:
    # layer_rule = [
    #   {
    #     match.namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd|desktop-widget-[^\"]*)$";
    #     blur = true;
    #     blur_ignore_alpha = 0.4;
    #     blur_popups = true;
    #   }
    #   {
    #     match.namespace = "^noctalia-(notification|dock|panel|attached-panel|osd)$";
    #     blur_optimized = false;
    #   }
    # ];
  };
in
{
  # Umbriel is installed by the NixOS module; only its user configuration is
  # written here so the old niri config can be re-enabled independently.
  xdg.configFile."umbriel/config.toml".source = umbrielConfig;
}
