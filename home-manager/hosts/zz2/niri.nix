{ config, ... }:

{
  imports = [ ../../shared/niri.nix ];

  config = {
    # The panel connector name flips between eDP-1 (Intel) and eDP-2 (NVIDIA)
    # depending on probe order (see nixos/shared/power.nix), so set VRR on both
    # names; niri caches the block for the output that is not present.
    #
    # VRR is not only smoother when frames arrive late: on Intel, VRR and PSR
    # are mutually exclusive, so enabling it also takes PSR out of the picture —
    # that is the "first movement after idle feels late" latency this fixed.
    programs.niri.settings.outputs = {
      "eDP-1" = {
        variable-refresh-rate = true;
      };
      "eDP-2" = {
        variable-refresh-rate = true;
      };
    };

    systemd.user.services.niri = {
      Unit = {
        Description = "A scrollable-tiling Wayland compositor";
        BindsTo = [ "graphical-session.target" ];
        Before = [ "graphical-session.target" ];
        Wants = [
          "graphical-session-pre.target"
          "xdg-desktop-autostart.target"
        ];
        After = [ "graphical-session-pre.target" ];
        PartOf = [ "graphical-session.target" ];
      };
      Service = {
        Slice = "session.slice";
        Type = "notify";
        ExecStart = "${config.programs.niri.package}/bin/niri --session";
        # niri auto-discovers both GPUs and creates a renderer per GPU:
        # Intel for eDP, NVIDIA for HDMI. The NVIDIA GPU is only kept awake
        # while an output is connected to it; the actual dGPU runtime-D3
        # behaviour is controlled by the kernel/NVIDIA driver, not by this
        # unit. Do not force a single renderer through environment variables
        # here, or HDMI output stops working.
      };
    };
  };
}
