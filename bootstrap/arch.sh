#!/usr/bin/env bash
#
# Bootstrap de Arch para el setup Nix.
# Pensado para una instalación nueva de Arch con systemd-boot.
# NO ejecutar a ciegas en el sistema actual: revisar antes.
#
set -euo pipefail

if [[ ${EUID} -ne 0 ]]; then
  echo "Ejecutá este script como root." >&2
  exit 1
fi

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
USER_NAME="demian"
BACKUP_DIR="/var/backups/nix-migration-$(date +%Y%m%d-%H%M%S)"

echo "==> Repo: ${REPO_DIR}"
echo "==> Backup: ${BACKUP_DIR}"

mkdir -p "${BACKUP_DIR}"

mapfile -t packages < "${REPO_DIR}/bootstrap/pacman-base.txt"
# Solo instala lo que falta; no hace un upgrade completo del sistema.
pacman -S --needed --noconfirm "${packages[@]}"

echo "==> Shell por defecto"
chsh -s /usr/bin/zsh "${USER_NAME}"

echo "==> Habilitando servicios base"
systemctl enable --now iwd.service
systemctl enable --now bluetooth.service
systemctl enable --now nix-daemon.service
systemctl enable greetd.service

systemctl disable sddm.service 2>/dev/null || true
systemctl disable tailscaled.service 2>/dev/null || true
systemctl disable reflector.timer 2>/dev/null || true

echo "==> Habilitando flakes"
if ! grep -q '^experimental-features' /etc/nix/nix.conf; then
  echo 'experimental-features = nix-command flakes' >> /etc/nix/nix.conf
fi

echo "==> Validando system-manager"
nix run github:numtide/system-manager -- build --flake "${REPO_DIR}#arch"

echo "==> Respaldando archivos que system-manager va a tomar"
for file in \
  /etc/greetd/config.toml \
  /etc/vconsole.conf \
  /etc/X11/xorg.conf.d/00-keyboard.conf \
  /etc/NetworkManager/conf.d/10-iwd.conf \
  /etc/systemd/zram-generator.conf \
  /etc/environment
do
  if [[ -e "${file}" ]]; then
    dest="${BACKUP_DIR}/$(echo "${file}" | sed 's|/|_|g')"
    cp -a "${file}" "${dest}"
    rm -f "${file}"
  fi
done

echo "==> Aplicando Home Manager"
sudo -u "${USER_NAME}" \
  env HOME="/home/${USER_NAME}" \
  bash -lc "cd '${REPO_DIR}' && nix run github:nix-community/home-manager/master -- switch --flake '.#demian@arch' -b backup"

echo "==> Aplicando system-manager"
nix run github:numtide/system-manager -- switch --flake "${REPO_DIR}#arch" --sudo

echo "==> Listo. Revisá greetd antes de reiniciar:"
echo "    /etc/greetd/start-hyprland"
echo "    systemctl status greetd"
