#!/usr/bin/env bash
#
# Checks rápidos del repo antes de un switch.
#
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NIX=(nix --extra-experimental-features 'nix-command flakes')

cd "${REPO_DIR}"

echo "==> Sintaxis de bootstrap"
for script in bootstrap/*.sh; do
  bash -n "${script}"
  echo "    OK ${script}"
done

echo "==> Whitespace de git"
git diff --check
git diff --cached --check
echo "    OK"

echo "==> Documentación"
for doc in README.md INSTALL.md ARCHITECTURE.md PACKS.md TROUBLESHOOTING.md CHANGELOG.md; do
  if [[ ! -f "${doc}" ]]; then
    echo "    FALTA ${doc}" >&2
    exit 1
  fi
  echo "    OK ${doc}"
done

echo "==> Flake"
"${NIX[@]}" flake check --no-build

echo "==> Home Manager"
"${NIX[@]}" eval \
  '.#homeConfigurations."demian@arch".config.home.packages' \
  --apply 'packages: builtins.length packages'

echo "==> system-manager"
"${NIX[@]}" eval \
  '.#systemConfigs.arch.config.environment.etc' \
  --apply 'files: builtins.attrNames files'

echo
echo "Checks OK"
