{
  username,
  ...
}:

{
  # Greeter authentication is owned by NixOS, not by DMS.
  #
  # Settings -> Greeter -> "Use system PAM authentication" only decides whether
  # dms-greeter edits /etc/pam.d/greetd; on NixOS it refuses every PAM/state
  # mutation (`dms-greeter sync` is disabled), so the switch is inert. Login
  # factors come from security.pam.services.greetd, which greetd runs as
  # `auth substack login` — the host's login stack decides what exists there
  # (zz2 pins pam_fprintd in it).
  #
  # The greeter reads a copy of ~/.config/dms/settings.json taken in greetd's
  # preStart, so greeter settings only apply on the next greetd start (reboot);
  # `nixos-rebuild switch` does not restart greetd.
  services = {
    displayManager = {
      dux-greeter = {
        enable = true;
        compositor = {
          name = "niri";
          customConfig = ''
            hotkey-overlay {
                skip-at-startup
            }

            environment {
                DMS_RUN_GREETER "1"
            }

            gestures {
               hot-corners {
                 off
               }
            }

            layout {
              background-color "#000000"
            }
          '';
        };
        configHome = "/home/${username}";
        logs = {
          save = true;
          path = "/tmp/dms-greeter.log";
        };
      };
    };
  };
}
