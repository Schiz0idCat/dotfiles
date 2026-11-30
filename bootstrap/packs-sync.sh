#!/usr/bin/env bash
#
# Reconcile pacman packages declared by the active user packs.
#
# Usage:
#   sudo ./bootstrap/packs-sync.sh --dry-run
#   sudo ./bootstrap/packs-sync.sh
#
# Packages installed by this script are tracked in /var/lib/dotfiles-packs.
# Packages that were already installed before the first sync are left alone
# unless --adopt is passed.
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=bootstrap/lib.sh
source "${SCRIPT_DIR}/lib.sh"

REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
STATE_DIR="/var/lib/dotfiles-packs"
PACMAN_STATE="${STATE_DIR}/pacman"
LOCK_FILE="/run/dotfiles-packs.lock"

DRY_RUN=0
ADOPT=0

usage() {
  cat <<'EOF'
Usage: sudo ./bootstrap/packs-sync.sh [--dry-run] [--adopt]

  --dry-run  Show what would be installed or removed.
  --adopt    Track already-installed packages as managed by this script.
EOF
}

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    --adopt) ADOPT=1 ;;
    -h | --help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: ${arg}" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if (( ! DRY_RUN )); then
  require_root

  if ! command -v flock >/dev/null 2>&1; then
    echo "ERROR: flock is required (util-linux)." >&2
    exit 1
  fi

  exec 9>"${LOCK_FILE}"
  if ! flock -n 9; then
    echo "ERROR: another packs-sync is already running." >&2
    exit 1
  fi
fi

load_state() {
  local file=$1

  if [[ -f "${file}" ]]; then
    grep -Ev '^[[:space:]]*(#|$)' "${file}" 2>/dev/null || true
  fi
}

eval_packs() {
  local attr=$1

  nix_eval --raw --apply 'builtins.concatStringsSep "\n"' \
    "${REPO_DIR}#homeConfigurations.\"demian@arch\".config.${attr}"
}

write_state() {
  local file=$1
  shift
  local tmp

  tmp="$(mktemp "${file}.XXXXXX")"
  if (( $# )); then
    printf '%s\n' "$@" | sort -u >"${tmp}"
  else
    : >"${tmp}"
  fi

  chmod 600 "${tmp}"
  mv -f "${tmp}" "${file}"
}

save_pacman_state() {
  write_state "${PACMAN_STATE}" "${!managed_pacman[@]}"
}

echo "==> Reading active packs from ${REPO_DIR}"

desired_pacman_raw="$(eval_packs my.pacmanPackageNames)"

desired_pacman=()
if [[ -n "${desired_pacman_raw}" ]]; then
  mapfile -t desired_pacman <<<"${desired_pacman_raw}"
fi

declare -A desired_pacman_set=()
for pkg in "${desired_pacman[@]}"; do
  desired_pacman_set["${pkg}"]=1
done

if (( DRY_RUN )) && [[ -d "${STATE_DIR}" ]] && [[ ! -r "${STATE_DIR}" ]]; then
  echo "WARN: managed package state is not readable; run with sudo for an accurate dry run." >&2
fi

declare -A managed_pacman=()
while IFS= read -r pkg; do
  if [[ -n "${pkg}" ]]; then
    managed_pacman["${pkg}"]=1
  fi
done < <(load_state "${PACMAN_STATE}")

declare -A installed_pacman=()
while IFS= read -r pkg; do
  if [[ -n "${pkg}" ]]; then
    installed_pacman["${pkg}"]=1
  fi
done < <(pacman -Qq)

echo "    pacman: ${desired_pacman[*]:-(none)}"

if (( ! DRY_RUN )); then
  if [[ -L "${STATE_DIR}" ]]; then
    echo "ERROR: ${STATE_DIR} must not be a symlink." >&2
    exit 1
  fi

  install -d -o root -g root -m 700 "${STATE_DIR}"
fi

failed_removals=0
unavailable_pacman=()
declare -A unavailable_pacman_set=()

check_pacman=()
for pkg in "${desired_pacman[@]}"; do
  if [[ ! -v installed_pacman["${pkg}"] ]]; then
    check_pacman+=("${pkg}")
  fi
done

if (( ${#check_pacman[@]} )); then
  if ! pacman -Si "${check_pacman[@]}" >/dev/null 2>&1; then
    for pkg in "${check_pacman[@]}"; do
      if ! pacman -Si "${pkg}" >/dev/null 2>&1; then
        unavailable_pacman+=("${pkg}")
        unavailable_pacman_set["${pkg}"]=1
        echo "WARN: pacman package '${pkg}' is not available; skipping it." >&2
        echo "Run: sudo pacman -Syu and check the enabled repositories." >&2
      fi
    done
  fi
fi

echo "==> Pacman"

pacman_state_dirty=0
to_install=()

for pkg in "${desired_pacman[@]}"; do
  if [[ -v installed_pacman["${pkg}"] ]]; then
    if [[ -v managed_pacman["${pkg}"] ]]; then
      echo "    present: ${pkg}"
    elif (( ADOPT )); then
      echo "    adopt: ${pkg}"
      if (( ! DRY_RUN )); then
        managed_pacman["${pkg}"]=1
        pacman_state_dirty=1
      fi
    else
      echo "    present (not managed): ${pkg}"
    fi
  elif [[ -v unavailable_pacman_set["${pkg}"] ]]; then
    continue
  else
    echo "    install: ${pkg}"
    to_install+=("${pkg}")
  fi
done

if (( ${#to_install[@]} )) && (( ! DRY_RUN )); then
  pacman -S --needed --noconfirm "${to_install[@]}"
  for pkg in "${to_install[@]}"; do
    managed_pacman["${pkg}"]=1
  done
  pacman_state_dirty=1
fi

to_remove=()
managed_pacman_keys=()
if (( ${#managed_pacman[@]} )); then
  mapfile -t managed_pacman_keys < <(printf '%s\n' "${!managed_pacman[@]}" | sort)
fi

for pkg in "${managed_pacman_keys[@]}"; do
  if [[ -v desired_pacman_set["${pkg}"] ]]; then
    continue
  fi

  if [[ ! -v installed_pacman["${pkg}"] ]]; then
    echo "    forget missing: ${pkg}"
    if (( ! DRY_RUN )); then
      unset "managed_pacman[${pkg}]"
      pacman_state_dirty=1
    fi
    continue
  fi

  echo "    remove: ${pkg}"
  if (( DRY_RUN )); then
    continue
  fi

  to_remove+=("${pkg}")
done

if (( ${#to_remove[@]} )); then
  if pacman -R --noconfirm "${to_remove[@]}"; then
    for pkg in "${to_remove[@]}"; do
      unset "managed_pacman[${pkg}]"
    done
    pacman_state_dirty=1
  else
    for pkg in "${to_remove[@]}"; do
      if pacman -R --noconfirm "${pkg}"; then
        unset "managed_pacman[${pkg}]"
        pacman_state_dirty=1
      else
        failed_removals=$((failed_removals + 1))
        echo "    WARN: could not remove ${pkg}; keeping it managed" >&2
      fi
    done
  fi
fi

if (( ! DRY_RUN && pacman_state_dirty )); then
  save_pacman_state
fi

if (( ${#unavailable_pacman[@]} || failed_removals )); then
  if (( DRY_RUN )); then
    echo "Dry run found pending issues; no changes applied." >&2
  else
    echo "Done with pending issues; see warnings above." >&2
  fi
  exit 1
fi

if (( DRY_RUN )); then
  echo "Dry run: no changes applied."
else
  echo "Done."
fi
