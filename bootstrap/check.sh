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
