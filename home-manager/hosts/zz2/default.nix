{ pkgs, aiBootstrap, ... }:

{
  imports = [
    ../../shared/host.nix
    ./niri.nix

    aiBootstrap.homeManagerModules.aiSystem
    aiBootstrap.homeManagerModules.aiControlledDsh
    aiBootstrap.homeManagerModules.aiSystemBackup
    aiBootstrap.homeManagerModules.aiSystemHostRotation
  ];

  services.aiSystem = {
    enable = true;
    artifactPath = "/home/zz/Project/ai-bootstrap/artifacts/ai-system";
    environment = {
      DATABASE_URL = "postgresql:///ai_system?host=/run/postgresql";
      AI_SYSTEM_WEB_CONTROL_ADDR = "127.0.0.1:3082";
      AI_SYSTEM_WEB_ORIGIN = "http://127.0.0.1:3080";
    };
  };

  services.aiControlledDsh = {
    enable = true;
    launchScript = "/home/zz/Project/ai-system/dsh-profile/launch.sh";
    hostTokenFile = "/home/zz/.config/ai-system/dsh-host-token";
    dshBin = "/etc/profiles/per-user/zz/bin/dsh";
  };

  services.aiSystemBackup = {
    enable = true;
    package = aiBootstrap.packages.x86_64-linux.ai-bootstrap;
    environment.DATABASE_URL = "postgresql:///ai_system?host=/run/postgresql";
    outputDirectory = "/home/zz/.local/state/ai-system/backups";
    keep = 7;
  };

  services.aiSystemHostRotation = {
    enable = true;
    package = aiBootstrap.packages.x86_64-linux.ai-bootstrap;
    adapterRef = "dsh-ai-controlled";
    runtime = "/home/zz/Project/ai-bootstrap/artifacts/ai-system/runtime";
    environment.DATABASE_URL = "postgresql:///ai_system?host=/run/postgresql";
  };

  # User lingering starts default.target at boot, before graphical login.
  # Codex manages the background server and its pairing socket after start exits.
  systemd.user.services.codex-remote-control = {
    Unit.Description = "Codex Remote Control";
    Install.WantedBy = [ "default.target" ];
    Service = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${pkgs.codex}/bin/codex remote-control start";
      ExecStop = "${pkgs.codex}/bin/codex remote-control stop";
      Restart = "on-failure";
      RestartSec = 15;
    };
  };
}
