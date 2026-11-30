#!/usr/bin/env bash
#
# Quick repo checks before a switch.
#
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NIX=(nix --extra-experimental-features 'nix-command flakes')

cd "${REPO_DIR}"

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

echo "==> pacman.conf"
for file in etc/pacman.conf etc/pacman.conf.multilib etc/pacman.conf.multilib.disabled; do
  if [[ ! -f "${file}" ]]; then
    echo "    MISSING ${file}" >&2
    exit 1
  fi
done
grep -qx 'NoUpgrade = etc/pacman.conf' etc/pacman.conf
grep -qx '# @@SYSTEM_REPOS@@' etc/pacman.conf
echo "    OK template"

echo "==> Flake"
"${NIX[@]}" flake check --no-build

echo "==> Home Manager"
"${NIX[@]}" eval \
  '.#homeConfigurations."demian@arch".config.home.packages' \
  --apply 'packages: builtins.length packages'

echo "==> Home Manager assertions"
"${NIX[@]}" eval \
  '.#homeConfigurations."demian@arch".config.assertions' \
  --apply 'assertions:
    let
      failed = builtins.filter (a: !a.assertion) assertions;
    in
    if failed == [ ] then
      true
    else
      throw (builtins.concatStringsSep "\n" (map (a: a.message) failed))'

echo "==> Pack external packages"
"${NIX[@]}" eval \
  '.#homeConfigurations."demian@arch".config.my.pacmanPackageNames' \
  --json

echo "==> system-manager"
"${NIX[@]}" eval \
  '.#systemConfigs.arch.config.environment.etc' \
  --apply 'files: builtins.attrNames files'
"${NIX[@]}" eval \
  '.#systemConfigs.arch.config.environment.etc' \
  --apply 'files: builtins.hasAttr "pacman.conf" files'

pacman_conf="$("${NIX[@]}" eval --raw \
  '.#systemConfigs.arch.config.environment.etc' \
  --apply 'files: files."pacman.conf".text')"
known_repos="$("${NIX[@]}" eval --raw \
  '.#systemConfigs.arch.config.my.knownSystemRepos' \
  --apply 'repos: builtins.concatStringsSep "\n" repos')"
required_repos="$("${NIX[@]}" eval --raw \
  '.#systemConfigs.arch.config.my.requiredSystemRepos' \
  --apply 'repos: builtins.concatStringsSep "\n" repos')"

echo "    known repos: ${known_repos//$'\n'/ }"
echo "    required repos: ${required_repos//$'\n'/ }"

if [[ "${pacman_conf}" == *'# @@SYSTEM_REPOS@@'* ]]; then
  echo "    ERROR: pacman.conf marker was not replaced" >&2
  exit 1
fi
if ! grep -qx 'NoUpgrade = etc/pacman.conf' <<<"${pacman_conf}"; then
  echo "    ERROR: generated pacman.conf is missing NoUpgrade" >&2
  exit 1
fi

while IFS= read -r repo; do
  [[ -n "${repo}" ]] || continue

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
done <<<"${known_repos}"

echo "    OK generated pacman.conf"

echo "==> Maintenance timers"
"${NIX[@]}" eval \
  '.#systemConfigs.arch.config.systemd.timers' \
  --apply 'timers:
    if builtins.hasAttr "nix-gc" timers then
      true
    else
      throw "missing nix-gc timer"'

echo
echo "Checks OK"
