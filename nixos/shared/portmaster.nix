{ ... }:

{
  # Portmaster replaces AdGuardHome. systemd-resolved is needed so Portmaster
  # can attribute DNS lookups to the requesting application on NixOS.
  services.resolved.enable = true;
  services.portmaster.enable = true;
}
