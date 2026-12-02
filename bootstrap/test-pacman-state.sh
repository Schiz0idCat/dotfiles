#!/usr/bin/env bash
#
# Exercise the pacman state helpers without touching pacman.
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=bootstrap/pacman-state.sh
source "${SCRIPT_DIR}/pacman-state.sh"

tmp="$(mktemp)"
trap 'rm -f "${tmp}"' EXIT

declare -A original=([foo]=1 [bar]=1)
state_save "${tmp}" original

declare -A loaded=()
state_load "${tmp}" loaded
[[ -v loaded[foo] ]]
[[ -v loaded[bar] ]]

state_forget loaded foo
[[ ! -v loaded[foo] ]]
[[ -v loaded[bar] ]]

state_save "${tmp}" loaded
grep -qx bar "${tmp}"
! grep -qx foo "${tmp}"

echo "    OK pacman state helpers"
