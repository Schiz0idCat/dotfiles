{
  config,
  lib,
  pkgs,
  ...
}:
let
  cacheCleanCfg = config.my.maintenance.cacheClean;

  cacheCleanup = pkgs.writeShellScript "cache-cleanup" ''
    # Remove regenerable application caches for Brave and Spotify.
    #
    # Usage: cache-cleanup [--dry-run] [--aggressive]
    #
    set -eu
    umask 077

    DRY_RUN=0
    AGGRESSIVE=0

    usage() {
      cat <<'EOF'
    Usage: cache-cleanup [--dry-run] [--aggressive]

      --dry-run     Show what would be removed without deleting anything.
      --aggressive  Also remove Spotify's Data directory (offline audio cache).
    EOF
    }

    for arg in "$@"; do
      case "$arg" in
        --dry-run) DRY_RUN=1 ;;
        --aggressive) AGGRESSIVE=1 ;;
        -h | --help)
          usage
          exit 0
          ;;
        *)
          echo "Unknown option: $arg" >&2
          usage >&2
          exit 1
          ;;
      esac
    done

    uid="$(id -u)"
    runtime="$XDG_RUNTIME_DIR"
    if [ -z "$runtime" ]; then
      runtime=/tmp
    fi
    lock_dir="$runtime/cache-cleanup-$uid"

    for command in pgrep flock; do
      if ! command -v "$command" >/dev/null 2>&1; then
        echo "Required command not found: $command" >&2
        exit 1
      fi
    done

    mkdir -p "$lock_dir"
    exec 9>"$lock_dir/lock"

    if ! flock -n 9; then
      echo "Another cache cleanup is already running."
      exit 0
    fi

    remove() {
      path=$1

      if [ ! -e "$path" ]; then
        return 0
      fi

      if [ "$DRY_RUN" -eq 1 ]; then
        printf 'would remove %s\n' "$path"
      else
        rm -rf -- "$path"
        printf 'removed %s\n' "$path"
      fi
    }

    is_running_brave() {
      pgrep -u "$uid" -x brave >/dev/null 2>&1 ||
        pgrep -u "$uid" -f '[/]brave' >/dev/null 2>&1
    }

    is_running_spotify() {
      pgrep -u "$uid" -x spotify >/dev/null 2>&1 ||
        pgrep -u "$uid" -f '[/]spotify' >/dev/null 2>&1
    }

    if is_running_brave; then
      echo "Brave is running; skipping Brave cache."
    else
      for profile in "$HOME"/.cache/BraveSoftware/*/*; do
        [ -d "$profile" ] || continue

        remove "$profile/Cache"
        remove "$profile/Code Cache"
        remove "$profile/GPUCache"
        remove "$profile/DawnCache"
        remove "$profile/DawnGraphiteCache"
        remove "$profile/GrShaderCache"
        remove "$profile/ShaderCache"
      done
    fi

    if is_running_spotify; then
      echo "Spotify is running; skipping Spotify cache."
    else
      spotify_cache="$HOME/.cache/spotify"

      for path in \
        "$spotify_cache/Browser/Cache" \
        "$spotify_cache/Browser/Code Cache" \
        "$spotify_cache/Browser/GPUCache" \
        "$spotify_cache/Browser/DawnWebGPUCache" \
        "$spotify_cache/Browser/DawnGraphiteCache" \
        "$spotify_cache/Default/Cache" \
        "$spotify_cache/Default/Code Cache" \
        "$spotify_cache/ShaderCache" \
        "$spotify_cache/GrShaderCache" \
        "$spotify_cache/GraphiteDawnCache" \
        "$spotify_cache/component_crx_cache" \
        "$spotify_cache/CertificateRevocation" \
        "$spotify_cache/WasmTtsEngine"
      do
        remove "$path"
      done

      if [ "$AGGRESSIVE" -eq 1 ]; then
        remove "$spotify_cache/Data"
      fi
    fi
  '';
in
{
  options.my.maintenance.cacheClean = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Run the periodic application cache cleanup.";
    };

    dates = lib.mkOption {
      type = lib.types.singleLineStr;
      default = "weekly";
      description = "systemd OnCalendar expression for the cache cleanup.";
    };
  };

  config = {
    systemd.user.services.cache-cleanup = lib.mkIf cacheCleanCfg.enable {
      Unit.Description = "Clean regenerable application caches";

      Service = {
        Type = "oneshot";
        ExecStart = "${cacheCleanup}";
        Nice = 19;
        IOSchedulingClass = "idle";
      };
    };

    systemd.user.timers.cache-cleanup = lib.mkIf cacheCleanCfg.enable {
      Unit.Description = "Application cache cleanup";

      Timer = {
        OnCalendar = cacheCleanCfg.dates;
        Persistent = true;
        RandomizedDelaySec = "1h";
        Unit = "cache-cleanup.service";
      };

      Install.WantedBy = [ "timers.target" ];
    };

    home.file = {
      ".local/bin/panels.sh" = {
        source = config.my.dotfile ".local/bin/panels.sh";
      };
      ".local/bin/power.sh" = {
        source = config.my.dotfile ".local/bin/power.sh";
      };
      ".local/bin/player.sh" = {
        source = config.my.dotfile ".local/bin/player.sh";
      };
      ".local/bin/bluetooth.sh" = {
        source = config.my.dotfile ".local/bin/bluetooth.sh";
      };
      ".local/bin/network.sh" = {
        source = config.my.dotfile ".local/bin/network.sh";
      };
      ".local/bin/cache-cleanup" = {
        source = cacheCleanup;
      };
      ".local/bin/cleanup-bash-files" = {
        source = config.my.dotfile ".local/bin/cleanup-bash-files";
      };
      ".local/bin/hdmi-audio" = {
        source = config.my.dotfile ".local/bin/hdmi-audio";
      };
    }
    // lib.optionalAttrs config.my.packEnabled.dev {
      ".local/bin/work_flow" = {
        source = config.my.dotfile ".local/bin/work_flow";
      };
    };
  };
}
