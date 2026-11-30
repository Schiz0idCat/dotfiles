{
  config,
  lib,
  ...
}:
let
  cfg = config.my.maintenance.nixGc;

  mkService = name: user: {
    description = "Nix garbage collection for ${name}";
    wants = [ "nix-daemon.service" ];
    unitConfig.After = [ "nix-daemon.service" ];
    environment = {
      HOME = user.home;
      NIX_REMOTE = "daemon";
      XDG_STATE_HOME = if user.stateHome != null then user.stateHome else "${user.home}/.local/state";
    };
    serviceConfig = {
      Type = "oneshot";
      User = name;
      # --delete-older-than expires generations and collects garbage in one
      # step; nix store gc alone does not remove old profile generations.
      ExecStart = "${cfg.package} --delete-older-than ${user.retention}";
      Nice = 19;
      IOSchedulingClass = "idle";
    };
  };

  mkTimer = _name: _user: {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = cfg.dates;
      Persistent = true;
      RandomizedDelaySec = cfg.randomizedDelaySec;
    };
  };
in
{
  options.my.maintenance.nixGc = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Run the Nix garbage collector on a timer.";
    };

    package = lib.mkOption {
      type = lib.types.str;
      default = "/usr/bin/nix-collect-garbage";
      description = "nix-collect-garbage executable to run.";
    };

    users = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule {
          options = {
            home = lib.mkOption {
              type = lib.types.str;
              description = "Home directory of the user.";
            };

            stateHome = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "XDG_STATE_HOME; defaults to <home>/.local/state.";
            };

            retention = lib.mkOption {
              type = lib.types.singleLineStr;
              default = "14d";
              description = "Generations older than this are expired.";
            };
          };
        }
      );
      default = {
        demian = {
          home = "/home/demian";
        };
      };
      description = "Users whose Nix and Home Manager profiles are expired.";
    };

    dates = lib.mkOption {
      type = lib.types.singleLineStr;
      default = "Sun *-*-* 03:00:00";
      description = "systemd OnCalendar expression for the garbage collector.";
    };

    randomizedDelaySec = lib.mkOption {
      type = lib.types.singleLineStr;
      default = "1h";
      description = "Randomized delay before each garbage collection.";
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.services = lib.mapAttrs' (
      name: user: lib.nameValuePair "nix-gc-${name}" (mkService name user)
    ) cfg.users;

    systemd.timers = lib.mapAttrs' (
      name: user: lib.nameValuePair "nix-gc-${name}" (mkTimer name user)
    ) cfg.users;
  };
}
