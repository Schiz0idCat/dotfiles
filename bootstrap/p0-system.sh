#!/usr/bin/env bash
#
# P0: aplicar system-manager, cambiar SDDM -> greetd y validar.
# Ejecutar con sudo desde el repo:
#   sudo ./bootstrap/p0-system.sh
#
# No reinicia la máquina.
#
# Variables opcionales:
#   SKIP_GPU=1   no ejecutar el setup de GPU de Home Manager
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=bootstrap/lib.sh
source "${SCRIPT_DIR}/lib.sh"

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

enable_flakes "${BACKUP_DIR}"

echo "==> Validando system-manager (build)"
build_system "${REPO_DIR}"

echo "==> Respaldando archivos de /etc"
backup_managed_etc "${BACKUP_DIR}"

echo "==> Aplicando system-manager"
switch_system "${REPO_DIR}"

echo "==> Configurando login"
switch_login

setup_gpu
verify_system

echo
echo "==> Estado"
printf "greetd: %s\n" "$(systemctl is-enabled greetd.service 2>/dev/null || echo no)"
printf "sddm:   %s\n" "$(systemctl is-enabled sddm.service 2>/dev/null || echo no instalado)"
echo
echo "Listo. NO se reinició nada."
echo "Probá greetd reiniciando:"
echo "  sudo reboot"
echo
echo "Si greetd falla, desde una TTY (Ctrl+Alt+F2):"
echo "  sudo systemctl status greetd"
echo "  journalctl -u greetd -n 50"
echo "  Hyprland   # arranca la sesión a mano"
echo
echo "Backup de /etc en: ${BACKUP_DIR}"
