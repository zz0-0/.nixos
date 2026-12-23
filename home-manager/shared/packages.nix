{
  pkgs,
  # creamlinux,
  ...
}:

{
  # Packages here are part of the Home Manager generation, so changing this
  # list still requires a `nixos-rebuild switch` (HM is embedded in NixOS).
  # For occasional or experimental GUI apps, prefer:
  #   nix run nixpkgs#some-app
  #   nix profile install nixpkgs#some-app
  # and keep this list for things you want present on every login.
  home.packages = with pkgs; [
    # Theme $ Appearance
    adw-gtk3
    colloid-icon-theme
    phinger-cursors
    libsForQt5.qt5ct
    kdePackages.qt6ct

    # Browsers & Communication
    brave
    teams-for-linux
    wechat

    # File Managers & Utilities
    # Old file manager, kept commented for rollback:
    # nautilus
    luciole
    file-roller
    gnome-disk-utility
    evince
    pciutils

    # Shell & CLI
    bat
    eza
    fd
    ripgrep

    # Image, Video & Audio Applications
    bluez
    kdePackages.kamoso

    # Media & Document Applications
    celluloid
    libreoffice-stable

    # 3D
    # blender

    # Download Managers
    # gopeed
    rayburst

    # Gaming
    # heroic
    # creamlinux

    # Wayland & DMS Utilities
    dux-search
    playerctl
    wl-clip-persist
    wl-clipboard
    i2c-tools

    # Audio clients (pactl is expected by Steam and some games)
    pulseaudio

    # AI
    codex
    deepseek-harness
  ];
}
