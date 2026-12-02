#!/usr/bin/env bash
#
# Quick repo checks before a switch.
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

# shellcheck source=bootstrap/lib.sh
source "${SCRIPT_DIR}/lib.sh"

cd "${REPO_DIR}"
require_command jq

state="$(eval_apply_state)"
pam_etc="$(jq -r '.pamEtc' <<<"${state}")"
known_repos=()
mapfile -t known_repos < <(jq -r '.knownSystemRepos[]' <<<"${state}")

echo "==> Bootstrap syntax"
for script in bootstrap/*.sh; do
  bash -n "${script}"
  echo "    OK ${script}"
done

echo "==> User script syntax"
while IFS= read -r script; do
  sh -n "${script}"
  echo "    OK ${script}"
done < <(find .local/bin .config/hypr -type f -name '*.sh' | sort)

echo "==> Shellcheck"
if command -v shellcheck >/dev/null 2>&1; then
  shellcheck -x -S warning bootstrap/*.sh
  echo "    OK"
else
  echo "    shellcheck not installed; skipped"
fi

echo "==> Git whitespace"
git diff --check
git diff --cached --check
echo "    OK"

echo "==> Documentation"
if [[ ! -f README.md ]]; then
  echo "    MISSING README.md" >&2
  exit 1
fi
echo "    OK README.md"

echo "==> Templates"
for file in etc/pacman.conf "etc/${pam_etc}"; do
  if [[ ! -f "${file}" ]]; then
    echo "    MISSING ${file}" >&2
    exit 1
  fi
done
grep -qx '# @@SYSTEM_REPOS@@' etc/pacman.conf
grep -qx '# @@NO_UPGRADE@@' etc/pacman.conf
grep -q '@@PAM_' "etc/${pam_etc}"

for repo in "${known_repos[@]}"; do
  for file in "etc/pacman.conf.${repo}" "etc/pacman.conf.${repo}.disabled"; do
    if [[ ! -f "${file}" ]]; then
      echo "    MISSING ${file}" >&2
      exit 1
    fi
  done
done
echo "    OK templates"

echo "==> Pacman state helpers"
./bootstrap/test-pacman-state.sh

echo "==> Flake"
"${NIX[@]}" flake check --no-build

echo "==> Home Manager"
"${NIX[@]}" eval \
  '.#homeConfigurations."demian@arch".config.home.packages' \
  --apply 'packages: builtins.length packages'

check_assertions() {
  local attr=$1

  "${NIX[@]}" eval "${attr}" \
    --apply 'assertions:
      let
        failed = builtins.filter (a: !a.assertion) assertions;
      in
      if failed == [ ] then
        true
      else
        throw (builtins.concatStringsSep "\n" (map (a: a.message) failed))'
}

echo "==> Home Manager assertions"
check_assertions '.#homeConfigurations."demian@arch".config.assertions'

echo "==> system-manager assertions"
check_assertions '.#systemConfigs.arch.config.assertions'

echo "==> Active units and capabilities"
jq -c '.activeUnits' <<<"${state}"
jq -c '.activeNixUnits' <<<"${state}"
jq -c '.activePacmanUnits' <<<"${state}"
jq -c '.activeCapabilities' <<<"${state}"
jq -c '.capabilityProviders' <<<"${state}"
jq -c '.pacmanPackages' <<<"${state}"

echo "==> Managed /etc files"
managed_etc=()
mapfile -t managed_etc < <(jq -r '.managedEtc[]' <<<"${state}")

for path in "${managed_etc[@]}"; do
  text="$(jq -r --arg path "${path}" '.managedEtcText[$path] // ""' <<<"${state}")"
  if [[ -z "${text}" ]]; then
    echo "    ERROR: generated /etc/${path} has no text content" >&2
    exit 1
  fi
done
echo "    OK managed files: ${managed_etc[*]}"

echo "==> System preconditions"
while IFS= read -r item; do
  [[ -n "${item}" ]] || continue

  etc="$(jq -r '.etc' <<<"${item}")"
  text="$(jq -r --arg path "${etc}" '.managedEtcText[$path] // ""' <<<"${state}")"

  if [[ -z "${text}" ]]; then
    echo "    ERROR: generated /etc/${etc} has no text content" >&2
    exit 1
  fi

  while IFS= read -r needle; do
    [[ -n "${needle}" ]] || continue

    if ! grep -Fq -- "${needle}" <<<"${text}"; then
      echo "    ERROR: generated /etc/${etc} is missing '${needle}'" >&2
      exit 1
    fi
  done < <(jq -r '.contains[]' <<<"${item}")
done < <(jq -c '.systemPreconditions[]' <<<"${state}")
echo "    OK system preconditions"

pacman_conf="$(jq -r '.managedEtcText["pacman.conf"]' <<<"${state}")"
required_repos="$(jq -r '.requiredSystemRepos[]' <<<"${state}")"

echo "    known repos: ${known_repos[*]}"
echo "    required repos: ${required_repos//$'\n'/ }"

if [[ "${pacman_conf}" == *'@@SYSTEM_REPOS@@'* || "${pacman_conf}" == *'@@NO_UPGRADE@@'* ]]; then
  echo "    ERROR: pacman.conf marker was not replaced" >&2
  exit 1
fi

for path in "${managed_etc[@]}"; do
  if ! grep -qx "NoUpgrade = etc/${path}" <<<"${pacman_conf}"; then
    echo "    ERROR: generated pacman.conf is missing NoUpgrade for ${path}" >&2
    exit 1
  fi
done

for repo in "${known_repos[@]}"; do
  if grep -Fxq "${repo}" <<<"${required_repos}"; then
    if ! grep -Fqx "[${repo}]" <<<"${pacman_conf}"; then
      echo "    ERROR: ${repo} is required but its block is commented" >&2
      exit 1
    fi
  else
    if ! grep -Fqx "#[${repo}]" <<<"${pacman_conf}"; then
      echo "    ERROR: ${repo} is not required but its block is enabled" >&2
      exit 1
    fi
  fi
done

echo "    OK generated pacman.conf"

echo "==> Maintenance"
./bootstrap/check-maintenance.sh

echo
echo "Checks OK"
