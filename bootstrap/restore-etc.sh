#!/usr/bin/env bash
#
# Restaura los archivos de /etc respaldados por bootstrap/arch.sh o bootstrap/p0-system.sh.
#
# Uso:
#   sudo ./bootstrap/restore-etc.sh --list
#   sudo ./bootstrap/restore-etc.sh [BACKUP_DIR]
#
set -euo pipefail

if [[ ${EUID} -ne 0 ]]; then
  echo "Ejecutá este script con sudo/root." >&2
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
  echo "No encontré un backup. Usá --list para ver los disponibles." >&2
  exit 1
fi

echo "==> Restaurando desde: ${BACKUP_DIR}"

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
  echo "No había archivos _etc_* en ese backup." >&2
  exit 1
fi

echo
echo "Restaurados ${restored} archivos."
echo "Reiniciá o reiniciá el display manager para aplicar los cambios."
