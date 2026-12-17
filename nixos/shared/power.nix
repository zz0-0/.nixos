{
  config,
  lib,
  pkgs,
  username,
  ...
}:

let
  display = config.laptop.display;
  wifi = config.laptop.wifi.interface;

  adapter = "/sys/class/power_supply/${config.laptop.power.adapter}/online";
  backlight = "/sys/class/backlight/${display.backlight}/brightness";

  # Empty strings mean "do not touch this setting on this host".
  brightnessFor =
    online:
    let
      value = if online == "0" then display.brightnessBattery else display.brightnessAC;
    in
    if value == null then "" else toString value;

  # Both niri instances read the same mode before their first frame. Niri
  # watches the resolved paths of includes, so changing the link on a power
  # event also updates a running session without a login-time modeset.
  managePanel = display.modeAC != null || display.modeBattery != null;
  panelPath = "/run/niri-panel.kdl";
  panelInclude = ''include optional=true "${panelPath}"'';
  panelConfig =
    mode:
    pkgs.writeText "niri-panel.kdl" (
      lib.optionalString (mode != null) ''
        output ${builtins.toJSON display.output} {
            mode ${builtins.toJSON mode}
            ${lib.optionalString display.variableRefreshRate "variable-refresh-rate"}
        }
      ''
    );

  selectPanel = lib.optionalString managePanel ''
    if [ -f "${adapter}" ] && [ "$(cat "${adapter}")" = "0" ]; then
      panel=${panelConfig display.modeBattery}
    else
      panel=${panelConfig display.modeAC}
    fi
    ${pkgs.coreutils}/bin/ln -sfnT "$panel" ${panelPath} || echo "Cannot set niri panel mode" >&2
  '';

  # Toggle WiFi power saving with AC state. The interface is optional so
  # hosts without a configured wireless device keep the old behaviour.
  wifiPowerScript =
    if wifi == null then
      ""
    else
      ''
        if [ -d "/sys/class/net/${wifi}" ]; then
          ${pkgs.iw}/bin/iw dev ${wifi} set power_save "$WIFI_POWER" 2>/dev/null || true
        fi
      '';

  # Runs as root at boot and on power supply changes.
  powerStateScript = pkgs.writeShellScript "power-state-change" ''
    set -eu

    ${selectPanel}

    ADAPTER="${adapter}"
    BACKLIGHT="${backlight}"

    if [ -f "$ADAPTER" ] && [ "$(cat "$ADAPTER")" = "0" ]; then
      BRIGHTNESS="${brightnessFor "0"}"
      PROFILE="power-saver"
      WIFI_POWER="on"
    else
      BRIGHTNESS="${brightnessFor "1"}"
      PROFILE="performance"
      WIFI_POWER="off"
    fi

    if [ -n "$BRIGHTNESS" ] && [ -w "$BACKLIGHT" ]; then
      echo "$BRIGHTNESS" > "$BACKLIGHT" || true
    fi

    ${pkgs.power-profiles-daemon}/bin/powerprofilesctl set "$PROFILE" 2>/dev/null || true

    ${wifiPowerScript}
  '';
in
{
  options.laptop = {
    power.adapter = lib.mkOption {
      type = lib.types.str;
      default = "ADP1";
      description = "power_supply device name used for AC state.";
    };

    wifi.interface = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Wireless interface used to toggle power saving on AC/battery.";
    };

    display = lib.mkOption {
      type = lib.types.submodule {
        options = {
          output = lib.mkOption {
            type = lib.types.str;
            default = "eDP-1";
            description = "Niri connector or stable make, model and serial string for the internal panel.";
          };
          variableRefreshRate = lib.mkOption {
            type = lib.types.bool;
            default = false;
            description = "Enable VRR for the managed panel in both the greeter and the desktop.";
          };
          backlight = lib.mkOption {
            type = lib.types.str;
            default = "intel_backlight";
            description = "Backlight device under /sys/class/backlight.";
          };
          brightnessAC = lib.mkOption {
            type = lib.types.nullOr lib.types.ints.unsigned;
            default = null;
            description = "Backlight level on AC. null leaves brightness alone.";
          };
          brightnessBattery = lib.mkOption {
            type = lib.types.nullOr lib.types.ints.unsigned;
            default = null;
            description = "Backlight level on battery. null leaves brightness alone.";
          };
          modeAC = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "niri output mode on AC. null leaves the mode alone.";
          };
          modeBattery = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "niri output mode on battery. null leaves the mode alone.";
          };
        };
      };
      default = { };
      description = "Display settings used by the AC/battery power-state service.";
    };
  };

  config = {
    services.upower.enable = true;

    # ── Power Profiles Daemon ──────────────────────────────────────────────
    # Switch profiles:  powerprofilesctl set power-saver|balanced|performance
    services.power-profiles-daemon.enable = true;

    # ── Intel WiFi power saving ────────────────────────────────────────────
    # i915 options are host-specific: zz2 uses the xe driver, so putting
    # i915 options here would silently do nothing on zz2.
    boot.extraModprobeConfig = ''
      options iwlwifi power_save=1
    '';

    # Disable the NMI watchdog: a small idle-power and jitter win.
    # Keep the existing 5s USB autosuspend delay (the kernel default is 2s);
    # this was deliberately made less aggressive for USB device stability.
    # The NVMe APST latency override that used to live here has been removed:
    # 200us is far below the default (100000us) and excludes the deeper,
    # lower-power APST states rather than enabling them.
    boot.kernelParams = [
      "nmi_watchdog=0"
      "usbcore.autosuspend=5"
    ];

    # ── SATA link power management ─────────────────────────────────────────
    # med_power_with_dipm saves roughly 1-1.5W on SATA drives.
    services.udev.extraRules = ''
      ACTION=="add", SUBSYSTEM=="scsi_host", KERNEL=="host*", ATTR{link_power_management_policy}="med_power_with_dipm"

      # Trigger the real work from a systemd service instead of running a
      # long script from udev. --no-block keeps the udev event short.
      ACTION=="add|change", SUBSYSTEM=="power_supply", ENV{POWER_SUPPLY_ONLINE}=="?*", RUN+="${pkgs.systemd}/bin/systemctl start --no-block power-state-change.service"
    '';

    # ── AC/battery state change ────────────────────────────────────────────
    systemd.services.power-state-change = {
      description = "Apply AC/battery power settings";
      # power-profiles-daemon.service is ordered After=multi-user.target, so
      # pulling this unit into multi-user.target creates an ordering cycle.
      # Hook into graphical.target instead (which is where PPD is wanted).
      after = [ "power-profiles-daemon.service" ];
      wants = [ "power-profiles-daemon.service" ];
      wantedBy = [ "graphical.target" ];
      path = [ pkgs.coreutils ];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = powerStateScript;
      };
    };

    # greetd can start before power-state-change has run. Seed the link here
    # too, without making the greeter wait for power-profiles-daemon.
    systemd.services.greetd.preStart = lib.mkIf managePanel (lib.mkBefore selectPanel);
    services.displayManager.dux-greeter.compositor.customConfig = lib.mkIf managePanel panelInclude;

    # Niri uses the first matching output block. Put the panel before the
    # DMS-generated outputs while leaving external monitors under DMS control.
    home-manager.users.${username}.xdg.configFile.niri-config-dms.text = lib.mkIf managePanel (
      lib.mkBefore panelInclude
    );

    # ── Brightness fixup ───────────────────────────────────────────────────
    # systemd-backlight restores the last brightness at boot, which can
    # overwrite the AC-appropriate value. Re-apply it once after restore.
    systemd.services.brightness-on-boot = {
      description = "Re-apply brightness after systemd-backlight restore";
      after = [ "systemd-backlight@backlight:${display.backlight}.service" ];
      wantedBy = [ "multi-user.target" ];
      path = [ pkgs.coreutils ];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = pkgs.writeShellScript "brightness-on-boot" ''
          set -eu

          ADAPTER="${adapter}"
          BACKLIGHT="${backlight}"

          [ -f "$ADAPTER" ] || exit 0
          [ -w "$BACKLIGHT" ] || exit 0

          if [ "$(cat "$ADAPTER")" = "0" ]; then
            BRIGHTNESS="${brightnessFor "0"}"
          else
            BRIGHTNESS="${brightnessFor "1"}"
          fi

          [ -n "$BRIGHTNESS" ] && echo "$BRIGHTNESS" > "$BACKLIGHT" || true
        '';
      };
    };
  };
}
