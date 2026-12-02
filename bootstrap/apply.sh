#!/usr/bin/env bash
#
# Apply the repository in the correct order: validate, Home Manager,
# system-manager, optional pacman database sync, then the package reconciler.
#
# Usage:
#   ./bootstrap/apply.sh [--sync] [--skip-check]
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

# shellcheck source=bootstrap/lib.sh
source "${SCRIPT_DIR}/lib.sh"
# shellcheck source=bootstrap/deps.sh
source "${SCRIPT_DIR}/deps.sh"

SYNC=0
CHECK=1

usage() {
  cat <<'EOF'
Usage: ./bootstrap/apply.sh [--sync] [--skip-check]

  --sync       Run `sudo pacman -Syu` before packs-sync.sh. Use this after
               enabling a repository.
  --skip-check Do not run bootstrap/check.sh first.
EOF
}

for arg in "$@"; do
  case "$arg" in
    --sync) SYNC=1 ;;
    --skip-check) CHECK=0 ;;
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

if [[ ${EUID} -eq 0 ]]; then
  echo "Run this script as your user; it invokes sudo where needed." >&2
  exit 1
fi

cd "${REPO_DIR}"
ensure_jq

if (( CHECK )); then
  echo "==> Repository checks"
  ./bootstrap/check.sh
fi

echo "==> Home Manager"
"${NIX[@]}" run .#home-manager -- switch --flake .#demian@arch -b backup

echo "==> system-manager"
sudo nix run .#system-manager -- switch --flake .#arch --sudo
verify_system

if (( SYNC )); then
  echo "==> Syncing pacman databases"
  sudo pacman -Syu
fi

echo "==> Pacman packages"
sudo ./bootstrap/packs-sync.sh --dry-run
sudo ./bootstrap/packs-sync.sh

echo
echo "If a keyring or PAM capability was just enabled, log out and back in"
echo "so the new PAM session takes effect."
