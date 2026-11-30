{
  config,
  lib,
  ...
}:
let
  nixGcCfg = config.my.maintenance.nixGc;
  btrfsCfg = config.my.maintenance.btrfsScrub;

  mkNixGcService = name: user: {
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
      ExecStart = "${nixGcCfg.package} --delete-older-than ${user.retention}";
      Nice = 19;
      IOSchedulingClass = "idle";
    };
  };

  mkNixGcTimer = _name: _user: {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = nixGcCfg.dates;
      Persistent = true;
      RandomizedDelaySec = nixGcCfg.randomizedDelaySec;
    };
  };

  mkBtrfsService = _name: mount: {
    description = "Btrfs scrub on ${mount.path}";
    unitConfig = {
      ConditionPathIsMountPoint = mount.path;
      RequiresMountsFor = mount.path;
    };
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${btrfsCfg.package} scrub start -B ${mount.path}";
      KillSignal = "SIGINT";
      Nice = 19;
      IOSchedulingClass = "idle";
    };
  };

  mkBtrfsTimer = _name: _mount: {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = btrfsCfg.dates;
      AccuracySec = btrfsCfg.accuracySec;
      Persistent = true;
      RandomizedDelaySec = btrfsCfg.randomizedDelaySec;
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

  options.my.maintenance.btrfsScrub = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Run btrfs scrub on the configured mounts.";
    };

    package = lib.mkOption {
      type = lib.types.str;
      default = "/usr/bin/btrfs";
      description = "btrfs executable to run.";
    };

    mounts = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule {
          options.path = lib.mkOption {
            type = lib.types.str;
            description = "Btrfs mount point to scrub.";
          };
        }
      );
      default = {
        root = {
          path = "/";
        };
      };
      description = "Btrfs mount points to scrub, keyed by unit name suffix.";
    };

    dates = lib.mkOption {
      type = lib.types.singleLineStr;
      default = "monthly";
      description = "systemd OnCalendar expression for the scrub.";
    };

    accuracySec = lib.mkOption {
      type = lib.types.singleLineStr;
      default = "1d";
      description = "systemd AccuracySec value for the scrub timer.";
    };

    randomizedDelaySec = lib.mkOption {
      type = lib.types.singleLineStr;
      default = "1w";
      description = "Randomized delay before each scrub.";
    };
  };

  config = lib.mkMerge [
    (lib.mkIf nixGcCfg.enable {
      systemd.services = lib.mapAttrs' (
        name: user: lib.nameValuePair "nix-gc-${name}" (mkNixGcService name user)
      ) nixGcCfg.users;

      systemd.timers = lib.mapAttrs' (
        name: user: lib.nameValuePair "nix-gc-${name}" (mkNixGcTimer name user)
      ) nixGcCfg.users;
    })

    (lib.mkIf btrfsCfg.enable {
      systemd.services = lib.mapAttrs' (
        name: mount: lib.nameValuePair "btrfs-scrub-${name}" (mkBtrfsService name mount)
      ) btrfsCfg.mounts;

      systemd.timers = lib.mapAttrs' (
        name: mount: lib.nameValuePair "btrfs-scrub-${name}" (mkBtrfsTimer name mount)
      ) btrfsCfg.mounts;
    })
  ];
}
