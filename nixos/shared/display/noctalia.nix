# Umbriel compositor. The Noctalia shell and its greeter are kept commented
# below while trying Dux Shell + Dux Greeter (the old greeter config lives in
# ./dms.nix).
{ pkgs, ... }:

{
  # Umbriel installs the compositor, its display-manager session, the
  # xdg-desktop-portal-umbriel backend, and the graphical-session plumbing.
  programs.umbriel = {
    enable = true;
    package = pkgs.umbriel;
    portalPackage = pkgs.xdg-desktop-portal-umbriel;
  };

  # Noctalia shell, kept commented while using Dux Shell:
  # programs.noctalia = {
  #   enable = true;
  #   package = pkgs.noctalia;
  #   # systemd.enable = true;
  # };

  # Noctalia Greeter, kept commented while Dux Greeter is active:
  # services.displayManager.noctalia-greeter = {
  #   enable = true;
  #   package = pkgs.noctalia-greeter;
  #
  #   settings = {
  #     session.default = "umbriel";
  #     appearance.theme_mode = "dark";
  #
  #     keyboard = {
  #       layout = "us";
  #       options = "numpad:mac";
  #       numlock = true;
  #     };
  #
  #     cursor = {
  #       theme = "phinger-cursors-light";
  #       size = 24;
  #       path = "${pkgs.phinger-cursors}/share/icons";
  #     };
  #
  #     # zz2 has a fingerprint reader in the login PAM stack. Start PAM as soon
  #     # as the password step appears so fprintd runs without pressing Enter.
  #     auth.auto_start_pam = true;
  #   };
  # };
}
