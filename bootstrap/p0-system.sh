#!/usr/bin/env bash
#
# P0: apply system-manager, switch SDDM -> greetd, and validate.
# Run with sudo from the repo:
#   sudo ./bootstrap/p0-system.sh
#
# Does not reboot the machine.
#
# Optional variables:
#   SKIP_GPU=1   do not run the Home Manager GPU setup
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=bootstrap/lib.sh
source "${SCRIPT_DIR}/lib.sh"
# shellcheck source=bootstrap/deps.sh
source "${SCRIPT_DIR}/deps.sh"

require_root

REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
BACKUP_DIR="/var/backups/nix-p0-$(date +%Y%m%d-%H%M%S)"

cd "${REPO_DIR}"
cleanup() {
  rm -f "${REPO_DIR}/result"
}
trap cleanup EXIT

echo "==> Repo: ${REPO_DIR}"
echo "==> Backup: ${BACKUP_DIR}"

mkdir -p "${BACKUP_DIR}"

"${SCRIPT_DIR}/maintenance.sh" "${BACKUP_DIR}"

ensure_jq

echo "==> Validating system-manager (build)"
build_system "${REPO_DIR}"

echo "==> Backing up /etc files"
backup_managed_etc "${BACKUP_DIR}"

echo "==> Applying system-manager"
switch_system "${REPO_DIR}"

echo "==> Configuring login"
switch_login

setup_gpu
verify_system

echo
echo "==> Status"
printf "greetd: %s\n" "$(systemctl is-enabled greetd.service 2>/dev/null || echo no)"
printf "sddm:   %s\n" "$(systemctl is-enabled sddm.service 2>/dev/null || echo not installed)"
echo
echo "Done. NOTHING was rebooted."
echo "Test greetd by rebooting:"
echo "  sudo reboot"
echo
echo "If greetd fails, from a TTY (Ctrl+Alt+F2):"
echo "  sudo systemctl status greetd"
echo "  journalctl -u greetd -n 50"
echo "  Hyprland   # starts the session manually"
echo
echo "Backup of /etc at: ${BACKUP_DIR}"
