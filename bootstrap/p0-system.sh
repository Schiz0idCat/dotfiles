#!/usr/bin/env bash
#
# P0: aplicar system-manager, cambiar SDDM -> greetd y validar.
# Ejecutar con sudo desde el repo:
#   sudo ./bootstrap/p0-system.sh
#
# No reinicia la máquina. Al final imprime el comando para reiniciar.
#
# Variables opcionales:
#   SKIP_GPU=1   no ejecutar el setup de GPU de Home Manager
#
set -euo pipefail

if [[ ${EUID} -ne 0 ]]; then
  echo "Ejecutá este script con sudo/root." >&2
  exit 1
fi

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="/var/backups/nix-p0-${STAMP}"

cd "${REPO_DIR}"
cleanup() {
  rm -f "${REPO_DIR}/result"
}
trap cleanup EXIT

export NIX_CONFIG='experimental-features = nix-command flakes'

echo "==> Repo: ${REPO_DIR}"
echo "==> Backup: ${BACKUP_DIR}"

mkdir -p "${BACKUP_DIR}"

# 1. Validar system-manager ANTES de tocar /etc.
echo "==> Validando system-manager (build)"
nix --extra-experimental-features 'nix-command flakes' \
  run github:numtide/system-manager -- \
  build --flake "${REPO_DIR}#arch"

# 2. Respaldar y quitar solo los archivos que system-manager va a gestionar.
#    system-manager se niega a sobrescribir archivos no gestionados.
echo "==> Respaldando archivos de /etc"
MANAGED_FILES=(
  /etc/greetd/config.toml
  /etc/greetd/start-hyprland
  /etc/vconsole.conf
  /etc/X11/xorg.conf.d/00-keyboard.conf
  /etc/NetworkManager/conf.d/10-iwd.conf
  /etc/systemd/zram-generator.conf
  /etc/environment
)

for file in "${MANAGED_FILES[@]}"; do
  if [[ -e "${file}" || -L "${file}" ]]; then
    dest="${BACKUP_DIR}/$(echo "${file}" | sed 's|/|_|g')"
    cp -a "${file}" "${dest}"
    rm -f "${file}"
    echo "    respaldado y removido: ${file}"
  fi
done

# 3. Aplicar system-manager.
echo "==> Aplicando system-manager"
nix --extra-experimental-features 'nix-command flakes' \
  run github:numtide/system-manager -- \
  switch --flake "${REPO_DIR}#arch" --sudo

# 4. Verificar que se aplicó de verdad.
echo "==> Verificando /etc"
if ! grep -q -- '--cmd /etc/greetd/start-hyprland' /etc/greetd/config.toml; then
  echo "ERROR: /etc/greetd/config.toml no quedó con --cmd /etc/greetd/start-hyprland" >&2
  echo "Backup disponible en: ${BACKUP_DIR}" >&2
  exit 1
fi

if [[ ! -x /etc/greetd/start-hyprland ]]; then
  echo "ERROR: /etc/greetd/start-hyprland no existe o no es ejecutable" >&2
  echo "Backup disponible en: ${BACKUP_DIR}" >&2
  exit 1
fi

if [[ ! -f /etc/NetworkManager/conf.d/10-iwd.conf ]]; then
  echo "ERROR: falta /etc/NetworkManager/conf.d/10-iwd.conf" >&2
  echo "Backup disponible en: ${BACKUP_DIR}" >&2
  exit 1
fi

echo "    OK: greetd, start-hyprland y NetworkManager/iwd"

# 5. Cambiar el display manager.
echo "==> Configurando login: greetd en lugar de SDDM"
systemctl disable sddm.service 2>/dev/null || true
systemctl enable greetd.service

# 6. GPUs para paquetes Nix (Home Manager avisa que falta en Arch).
if [[ "${SKIP_GPU:-0}" != "1" ]]; then
  GPU_SETUP=""
  for candidate in /nix/store/*-non-nixos-gpu; do
    if [[ -x "${candidate}/bin/non-nixos-gpu-setup" ]]; then
      GPU_SETUP="${candidate}/bin/non-nixos-gpu-setup"
      break
    fi
  done

  if [[ -n "${GPU_SETUP}" ]]; then
    echo "==> Configurando GPU para paquetes Nix"
    if ! "${GPU_SETUP}"; then
      echo "ADVERTENCIA: falló ${GPU_SETUP}; las apps Nix pueden no tener aceleración." >&2
    fi
  else
    echo "ADVERTENCIA: no encontré non-nixos-gpu-setup; se omite el setup de GPU." >&2
  fi
fi

# 7. Estado final.
echo
echo "==> Estado"
systemctl is-enabled sddm.service 2>/dev/null || true
systemctl is-enabled greetd.service 2>/dev/null || true
echo
echo "Listo. NO se reinició nada."
echo "Probá greetd reiniciando:"
echo "  sudo reboot"
echo
echo "Si greetd falla, desde una TTY (Ctrl+Alt+F2):"
echo "  sudo systemctl enable sddm"
echo "  sudo systemctl start sddm"
echo
echo "Backup de /etc en: ${BACKUP_DIR}"
