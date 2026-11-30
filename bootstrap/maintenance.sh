#!/usr/bin/env bash
#
# Idempotent maintenance setup shared by bootstrap/arch.sh and
# bootstrap/p0-system.sh.
#
# Usage: sudo ./bootstrap/maintenance.sh [backup-dir]
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=bootstrap/lib.sh
source "${SCRIPT_DIR}/lib.sh"

require_root

BACKUP_DIR="${1:-/var/backups/nix-maintenance-$(date +%Y%m%d-%H%M%S)}"
mkdir -p "${BACKUP_DIR}"

echo "==> Installing pacman-contrib"
pacman -S --needed --noconfirm pacman-contrib

echo "==> Enabling paccache.timer"
systemctl enable --now paccache.timer

echo "==> Configuring Nix"
configure_nix "${BACKUP_DIR}"
systemctl enable --now nix-daemon.service
systemctl restart nix-daemon.service

echo
echo "Maintenance setup complete."
echo "Backup at: ${BACKUP_DIR}"
