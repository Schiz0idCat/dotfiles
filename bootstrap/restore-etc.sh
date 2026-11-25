#!/usr/bin/env bash
#
# Restore the /etc files backed up by bootstrap/arch.sh or bootstrap/p0-system.sh.
#
# Usage:
#   sudo ./bootstrap/restore-etc.sh --list
#   sudo ./bootstrap/restore-etc.sh [BACKUP_DIR]
#
set -euo pipefail

if [[ ${EUID} -ne 0 ]]; then
  echo "Run this script with sudo/root." >&2
  exit 1
fi

if [[ "${1:-}" == "--list" ]]; then
  ls -dt /var/backups/nix-* 2>/dev/null || true
  exit 0
fi

BACKUP_DIR="${1:-}"
if [[ -z "${BACKUP_DIR}" ]]; then
  BACKUP_DIR="$(ls -dt /var/backups/nix-* 2>/dev/null | head -n 1 || true)"
fi

if [[ -z "${BACKUP_DIR}" || ! -d "${BACKUP_DIR}" ]]; then
  echo "No backup found. Use --list to see available backups." >&2
  exit 1
fi

echo "==> Restoring from: ${BACKUP_DIR}"

restored=0
for source in "${BACKUP_DIR}"/_etc_*; do
  [[ -e "${source}" ]] || continue

  name="$(basename "${source}")"
  target="/${name//_//}"

  mkdir -p "$(dirname "${target}")"
  cp -a "${source}" "${target}"
  echo "    ${target}"
  restored=$((restored + 1))
done

if [[ "${restored}" -eq 0 ]]; then
  echo "No _etc_* files found in that backup." >&2
  exit 1
fi

echo
echo "Restored ${restored} files."
echo "Reboot or restart the display manager to apply the changes."
