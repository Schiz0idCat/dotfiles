#!/usr/bin/env bash
#
# Arch bootstrap for the Nix setup.
# Intended for a fresh Arch installation with systemd-boot.
# DO NOT run blindly on an already configured system.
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

echo "==> Installing pacman base packages"
mapfile -t packages < <(grep -Ev '^[[:space:]]*(#|$)' "${REPO_DIR}/bootstrap/pacman-base.txt")
if (( ${#packages[@]} == 0 )); then
  echo "ERROR: bootstrap/pacman-base.txt has no valid packages." >&2
  exit 1
fi
pacman -S --needed --noconfirm "${packages[@]}"

echo "==> Default shell"
chsh -s /usr/bin/zsh "${USER_NAME}"

echo "==> Enabling base services"
systemctl enable --now iwd.service
systemctl enable --now bluetooth.service
systemctl enable --now nix-daemon.service
systemctl enable --now cups.service
systemctl enable --now reflector.timer
systemctl enable greetd.service

systemctl disable sddm.service 2>/dev/null || true
systemctl disable tailscaled.service 2>/dev/null || true

enable_flakes "${BACKUP_DIR}"

echo "==> Validating system-manager"
build_system "${REPO_DIR}"

echo "==> Backing up /etc files"
backup_managed_etc "${BACKUP_DIR}"

echo "==> Applying Home Manager"
sudo -u "${USER_NAME}" \
  env HOME="/home/${USER_NAME}" NIX_CONFIG="${NIX_CONFIG}" \
  nix --extra-experimental-features 'nix-command flakes' \
  run "${REPO_DIR}#home-manager" -- \
  switch --flake "${REPO_DIR}#demian@arch" -b backup

echo "==> Applying system-manager"
switch_system "${REPO_DIR}"

echo "==> Configuring login"
switch_login

setup_gpu
verify_system

echo
echo "Done. Nothing was rebooted."
echo "Test greetd by rebooting:"
echo "  sudo reboot"
echo
echo "If greetd fails, from a TTY (Ctrl+Alt+F2):"
echo "  sudo systemctl status greetd"
echo "  journalctl -u greetd -n 50"
echo "  Hyprland   # starts the session manually"
echo
echo "Backup at: ${BACKUP_DIR}"
