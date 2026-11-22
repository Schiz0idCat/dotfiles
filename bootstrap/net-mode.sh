#!/usr/bin/env bash
#
# Alterna entre iwd + systemd-networkd y NetworkManager.
# El cambio es persistente: ajusta qué servicios quedan habilitados.
#
# Uso:
#   ./bootstrap/net-mode.sh status          # no requiere root
#   sudo ./bootstrap/net-mode.sh home
#   sudo ./bootstrap/net-mode.sh university
#
set -euo pipefail

require_root() {
  if [[ ${EUID} -ne 0 ]]; then
    echo "Para cambiar de modo necesitás sudo/root." >&2
    exit 1
  fi
}

show_status() {
  local service enabled active
  for service in iwd systemd-networkd NetworkManager; do
    enabled="$(systemctl is-enabled "${service}" 2>/dev/null || true)"
    active="$(systemctl is-active "${service}" 2>/dev/null || true)"
    printf "%-20s enabled=%-8s active=%s\n" \
      "${service}" "${enabled:-no}" "${active:-no}"
  done
}

case "${1:-}" in
  status)
    show_status
    ;;

  home)
    require_root
    echo "==> Modo casa: iwd + systemd-networkd"
    systemctl disable --now NetworkManager.service 2>/dev/null || true
    systemctl enable --now systemd-networkd.service
    systemctl enable --now iwd.service
    show_status
    ;;

  university)
    require_root
    echo "==> Modo universidad: NetworkManager con backend iwd"
    systemctl disable --now systemd-networkd.service
    systemctl enable --now iwd.service
    systemctl enable --now NetworkManager.service
    show_status
    ;;

  *)
    echo "Uso: $0 {status|home|university}" >&2
    exit 1
    ;;
esac
