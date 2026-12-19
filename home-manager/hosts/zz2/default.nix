{ pkgs, aiBootstrap, ... }:

{
  imports = [
    ../../shared/host.nix
    ./niri.nix

    aiBootstrap.homeManagerModules.aiSystem
  ];

  services.aiSystem = {
    enable = true;
    artifactPath = "/home/zz/Project/ai-bootstrap/artifacts/ai-system";
    environment = {
      DATABASE_URL = "postgresql:///ai_system?host=/run/postgresql";
    };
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
