{ ... }:

{
  imports = [
    ./acme-sh.nix
    ./audio/pipewire.nix
    ./bluetooth.nix
    ./boot.nix
    ./desktop.nix
    ./display/dms.nix
    # ./dns.nix
    ./fonts.nix
    ./firmware.nix
    ./i18n.nix
    ./network.nix
    ./nix.nix
    ./performance.nix
    ./portmaster.nix
    ./power.nix
    ./programs/evolution.nix
    # ./programs/steam.nix
    ./security.nix
    ./sops.nix
    ./users.nix
  ];
}
