{
  ...
}:

{
  # Fingerprint reader (zz2 only; zz has no reader).
  #
  # The DMS greeter does not own PAM on NixOS: it authenticates through greetd,
  # whose stack is `auth substack login`, so the login screen gets fingerprint
  # from the pam_fprintd rule in security.pam.services.login. Pin fprintAuth
  # explicitly so changing the fprintd module's enablePam default cannot
  # silently drop fingerprint at login again.
  services.fprintd.enable = true;
  security.pam.services.login.fprintAuth = true;
}
