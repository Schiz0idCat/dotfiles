#!/usr/bin/env bash
#
# Bootstrap tool dependencies that are not part of the Nix graph.
#
set -euo pipefail

ensure_jq() {
  # Root scripts do not inherit the user's Nix profile. Ensure the pacman
  # package exists even when `jq` is currently visible via Home Manager.
  if pacman -Qq jq >/dev/null 2>&1; then
    return 0
  fi

  echo "==> Installing jq for bootstrap checks"
  if [[ ${EUID} -eq 0 ]]; then
    pacman -S --needed --noconfirm jq
  else
    sudo pacman -S --needed --noconfirm jq
  fi
}
