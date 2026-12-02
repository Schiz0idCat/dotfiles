#!/usr/bin/env bash
#
# State and package-query helpers for the pacman reconciler.
# Sourced by bootstrap/packs-sync.sh.
#
set -euo pipefail

state_load() {
  local file=$1
  local -n out=$2

  if [[ -f "${file}" ]]; then
    while IFS= read -r pkg; do
      [[ -n "${pkg}" ]] && out["${pkg}"]=1
    done < <(grep -Ev '^[[:space:]]*(#|$)' "${file}" 2>/dev/null || true)
  fi
}

state_save() {
  local file=$1
  local -n ref=$2
  local tmp

  tmp="$(mktemp "${file}.XXXXXX")"
  if (( ${#ref[@]} )); then
    printf '%s\n' "${!ref[@]}" | sort -u >"${tmp}"
  else
    : >"${tmp}"
  fi

  chmod 600 "${tmp}"
  mv -f "${tmp}" "${file}"
}

state_forget() {
  local -n ref=$1
  shift
  local pkg

  for pkg in "$@"; do
    unset "ref[${pkg}]"
  done
}

pacman_installed() {
  local -n out=$1
  local pkg

  while IFS= read -r pkg; do
    [[ -n "${pkg}" ]] && out["${pkg}"]=1
  done < <(pacman -Qq)
}

pacman_available() {
  local -n out=$1
  shift
  local pkg

  for pkg in "$@"; do
    if pacman -Si "${pkg}" >/dev/null 2>&1; then
      out["${pkg}"]=1
    fi
  done
}
