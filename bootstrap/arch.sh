#!/usr/bin/env bash
#
# Bootstrap de Arch para el setup Nix.
# Pensado para una instalación nueva de Arch con systemd-boot.
# NO ejecutar a ciegas en un sistema ya configurado.
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=bootstrap/lib.sh
source "${SCRIPT_DIR}/lib.sh"

require_root

REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
USER_NAME="demian"
BACKUP_DIR="/var/backups/nix-arch-$(date +%Y%m%d-%H%M%S)"

echo "==> Repo: ${REPO_DIR}"
echo "==> Backup: ${BACKUP_DIR}"

mkdir -p "${BACKUP_DIR}"

echo "==> Instalando paquetes base de pacman"
mapfile -t packages < <(grep -Ev '^[[:space:]]*(#|$)' "${REPO_DIR}/bootstrap/pacman-base.txt")
if (( ${#packages[@]} == 0 )); then
  echo "ERROR: bootstrap/pacman-base.txt no tiene paquetes válidos." >&2
  exit 1
fi
pacman -S --needed --noconfirm "${packages[@]}"

echo "==> Shell por defecto"
chsh -s /usr/bin/zsh "${USER_NAME}"

echo "==> Habilitando servicios base"
systemctl enable --now iwd.service
systemctl enable --now bluetooth.service
systemctl enable --now nix-daemon.service
systemctl enable --now cups.service
systemctl enable --now reflector.timer
systemctl enable greetd.service

systemctl disable sddm.service 2>/dev/null || true
systemctl disable tailscaled.service 2>/dev/null || true

enable_flakes "${BACKUP_DIR}"

echo "==> Validando system-manager"
build_system "${REPO_DIR}"

echo "==> Respaldando archivos de /etc"
backup_managed_etc "${BACKUP_DIR}"

echo "==> Aplicando Home Manager"
sudo -u "${USER_NAME}" \
  env HOME="/home/${USER_NAME}" NIX_CONFIG="${NIX_CONFIG}" \
  nix --extra-experimental-features 'nix-command flakes' \
  run "${REPO_DIR}#home-manager" -- \
  switch --flake "${REPO_DIR}#demian@arch" -b backup

echo "==> Aplicando system-manager"
switch_system "${REPO_DIR}"

echo "==> Configurando login"
switch_login

setup_gpu
verify_system

echo
echo "Listo. No se reinició nada."
echo "Probá greetd reiniciando:"
echo "  sudo reboot"
echo
echo "Si greetd falla, desde una TTY (Ctrl+Alt+F2):"
echo "  sudo systemctl status greetd"
echo "  journalctl -u greetd -n 50"
echo "  Hyprland   # arranca la sesión a mano"
echo
echo "Backup en: ${BACKUP_DIR}"
