#!/usr/bin/env bash
#
# Preflight and postflight checks for the pacman reconciler.
# Sourced by bootstrap/packs-sync.sh; expects jq and my.applyState JSON.
#
set -euo pipefail

preflight_repos() {
  local state=$1
  local repo

  while IFS= read -r repo; do
    [[ -n "${repo}" ]] || continue

    if ! grep -Fqx "[${repo}]" /etc/pacman.conf; then
      echo "ERROR: required repository '[${repo}]' is not enabled in /etc/pacman.conf." >&2
      echo "Run: sudo nix run .#system-manager -- switch --flake .#arch --sudo" >&2
      return 1
    fi
  done < <(jq -r '.requiredSystemRepos[]' <<<"${state}")
}

preflight_preconditions() {
  local state=$1
  local item etc needle

  while IFS= read -r item; do
    [[ -n "${item}" ]] || continue

    etc="$(jq -r '.etc' <<<"${item}")"

    while IFS= read -r needle; do
      [[ -n "${needle}" ]] || continue

      if ! grep -Fq -- "${needle}" "/etc/${etc}" 2>/dev/null; then
        echo "ERROR: system precondition failed: /etc/${etc} is missing '${needle}'." >&2
        echo "Run: sudo nix run .#system-manager -- switch --flake .#arch --sudo" >&2
        return 1
      fi
    done < <(jq -r '.contains[]' <<<"${item}")
  done < <(jq -c '.systemPreconditions[]' <<<"${state}")
}

postflight_required_paths() {
  local state=$1
  local path

  while IFS= read -r path; do
    [[ -n "${path}" ]] || continue

    if [[ ! -f "${path}" ]]; then
      echo "ERROR: required file missing after package installation: ${path}" >&2
      return 1
    fi
  done < <(jq -r '.requiredPaths[]' <<<"${state}")
}
