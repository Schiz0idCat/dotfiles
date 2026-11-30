{
  ...
}:
{
  # Weekly per-user Nix garbage collection. Running as demian is required so
  # --delete-older-than sees the Home Manager profile in ~/.local/state.
  systemd.services.nix-gc = {
    description = "Nix garbage collection";
    environment.HOME = "/home/demian";
    serviceConfig = {
      Type = "oneshot";
      User = "demian";
      Group = "demian";
      ExecStart = "/usr/bin/nix-collect-garbage --delete-older-than 14d";
      Nice = 19;
      IOSchedulingClass = "idle";
    };
  };

  systemd.timers.nix-gc = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "weekly";
      Persistent = true;
      RandomizedDelaySec = "1h";
    };
  };
}
