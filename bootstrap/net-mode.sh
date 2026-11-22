#!/usr/bin/env bash
#
# Alterna entre iwd + systemd-networkd y NetworkManager.
#
# Uso:
#   sudo ./bootstrap/net-mode.sh status
#   sudo ./bootstrap/net-mode.sh home
#   sudo ./bootstrap/net-mode.sh university
#
set -euo pipefail

if [[ ${EUID} -ne 0 ]]; then
  echo "Ejecutá este script con sudo/root." >&2
  exit 1
fi

show_status() {
  local service
  for service in iwd systemd-networkd NetworkManager; do
    printf "%-20s enabled=%-8s active=%s\n" \
      "${service}" \
      "$(systemctl is-enabled "${service}" 2>/dev/null || echo no)" \
      "$(systemctl is-active "${service}" 2>/dev/null || echo no)"
  done
}

case "${1:-}" in
  status)
    show_status
    ;;

  home)
    echo "==> Modo casa: iwd + systemd-networkd"
    systemctl stop NetworkManager.service 2>/dev/null || true
    systemctl start systemd-networkd.service
    systemctl start iwd.service
    show_status
    ;;

  university)
    echo "==> Modo universidad: NetworkManager con backend iwd"
    systemctl stop systemd-networkd.service
    systemctl start iwd.service
    systemctl start NetworkManager.service
    show_status
    ;;

  *)
    echo "Uso: $0 {status|home|university}" >&2
    exit 1
    ;;
esac
