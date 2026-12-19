{ stateVersion, aiBootstrap, ... }:

{
  imports = [
    ./hardware-configuration.nix

    # Host-specific overrides
    ./hostname.nix
    ./modules/gpu.nix
    ./modules/boot-tuning.nix
    ./modules/hibernate.nix
    ./modules/intel-lpmd.nix
    ./modules/peripherals.nix
    ./modules/goodix-custom-driver.nix
    ./modules/btintel-pcie-fix.nix
    ./security.nix

    # Shared NixOS baseline
    ../../shared

    aiBootstrap.nixosModules.aiSystemPostgres
  ];

  services.aiSystemPostgres = {
    enable = true;
    database = "ai_system";
    databaseUser = "zz";
  };

  # Niri reports the same panel ID on both eDP-1 and eDP-2. VRR also keeps
  # Intel PSR from delaying the first movement after idle.
  laptop.display = {
    output = "BOE NS160MZ0-M00 0x00000075";
    variableRefreshRate = true;
    backlight = "intel_backlight";
    brightnessAC = 496;
    brightnessBattery = 150;
    modeAC = "3200x2000@165.000";
    modeBattery = "3200x2000@60.001";
  };

  # Disable WiFi power saving while on AC; re-enable it on battery.
  laptop.wifi.interface = "wlp0s20f3";

  system.stateVersion = stateVersion;
}
