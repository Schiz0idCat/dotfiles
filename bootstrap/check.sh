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
nix_gc_enabled="$("${NIX[@]}" eval --json \
  '.#systemConfigs.arch.config.my.maintenance.nixGc.enable')"

if [[ "${nix_gc_enabled}" == "true" ]]; then
  mapfile -t nix_gc_users < <("${NIX[@]}" eval --raw \
    '.#systemConfigs.arch.config.my.maintenance.nixGc.users' \
    --apply 'users: builtins.concatStringsSep "\n" (builtins.attrNames users)')

  nix_gc_timers="$("${NIX[@]}" eval --raw \
    '.#systemConfigs.arch.config.systemd.timers' \
    --apply 'timers: builtins.concatStringsSep "\n" (builtins.attrNames timers)')"

  nix_gc_dates="$("${NIX[@]}" eval --raw \
    '.#systemConfigs.arch.config.my.maintenance.nixGc.dates')"
  nix_gc_delay="$("${NIX[@]}" eval --raw \
    '.#systemConfigs.arch.config.my.maintenance.nixGc.randomizedDelaySec')"

  if (( ${#nix_gc_users[@]} == 0 )); then
    echo "    no Nix GC users configured"
  fi

  for user in "${nix_gc_users[@]}"; do
    home="$("${NIX[@]}" eval --raw \
      ".#systemConfigs.arch.config.my.maintenance.nixGc.users.\"${user}\".home")"
    retention="$("${NIX[@]}" eval --raw \
      ".#systemConfigs.arch.config.my.maintenance.nixGc.users.\"${user}\".retention")"
    state_home="$("${NIX[@]}" eval --raw \
      ".#systemConfigs.arch.config.my.maintenance.nixGc.users.\"${user}\"" \
      --apply 'user: if user.stateHome != null then user.stateHome else "${user.home}/.local/state"')"
    unit="$("${NIX[@]}" eval --raw \
      '.#systemConfigs.arch.config.systemd.units' \
      --apply "units: units.\"nix-gc-${user}.service\".text")"
    timer="$("${NIX[@]}" eval --raw \
      '.#systemConfigs.arch.config.systemd.units' \
      --apply "units: units.\"nix-gc-${user}.timer\".text")"

    grep -Fqx "nix-gc-${user}" <<<"${nix_gc_timers}"
    grep -Fqx "User=${user}" <<<"${unit}"
    grep -Fqx "Environment=\"HOME=${home}\"" <<<"${unit}"
    grep -Fqx 'Environment="NIX_REMOTE=daemon"' <<<"${unit}"
    grep -Fqx "Environment=\"XDG_STATE_HOME=${state_home}\"" <<<"${unit}"
    grep -Fqx 'Wants=nix-daemon.service' <<<"${unit}"
    grep -Fqx 'After=nix-daemon.service' <<<"${unit}"
    grep -Fq -- "--delete-older-than ${retention}" <<<"${unit}"
    grep -Fqx "OnCalendar=${nix_gc_dates}" <<<"${timer}"
    grep -Fqx 'Persistent=true' <<<"${timer}"
    grep -Fqx "RandomizedDelaySec=${nix_gc_delay}" <<<"${timer}"
    grep -Fqx 'WantedBy=timers.target' <<<"${timer}"
    echo "    OK nix-gc-${user} (${retention})"
  done
else
  echo "    nix-gc disabled"
fi

echo "==> Btrfs scrub"
btrfs_enabled="$("${NIX[@]}" eval --json \
  '.#systemConfigs.arch.config.my.maintenance.btrfsScrub.enable')"

if [[ "${btrfs_enabled}" == "true" ]]; then
  mapfile -t btrfs_mounts < <("${NIX[@]}" eval --raw \
    '.#systemConfigs.arch.config.my.maintenance.btrfsScrub.mounts' \
    --apply 'mounts: builtins.concatStringsSep "\n" (builtins.attrNames mounts)')

  btrfs_dates="$("${NIX[@]}" eval --raw \
    '.#systemConfigs.arch.config.my.maintenance.btrfsScrub.dates')"
  btrfs_accuracy="$("${NIX[@]}" eval --raw \
    '.#systemConfigs.arch.config.my.maintenance.btrfsScrub.accuracySec')"
  btrfs_delay="$("${NIX[@]}" eval --raw \
    '.#systemConfigs.arch.config.my.maintenance.btrfsScrub.randomizedDelaySec')"
  btrfs_timers="$("${NIX[@]}" eval --raw \
    '.#systemConfigs.arch.config.systemd.timers' \
    --apply 'timers: builtins.concatStringsSep "\n" (builtins.attrNames timers)')"

  if (( ${#btrfs_mounts[@]} == 0 )); then
    echo "    no btrfs mounts configured"
  fi

  for name in "${btrfs_mounts[@]}"; do
    path="$("${NIX[@]}" eval --raw \
      ".#systemConfigs.arch.config.my.maintenance.btrfsScrub.mounts.\"${name}\".path")"
    unit="$("${NIX[@]}" eval --raw \
      '.#systemConfigs.arch.config.systemd.units' \
      --apply "units: units.\"btrfs-scrub-${name}.service\".text")"
    timer="$("${NIX[@]}" eval --raw \
      '.#systemConfigs.arch.config.systemd.units' \
      --apply "units: units.\"btrfs-scrub-${name}.timer\".text")"

    grep -Fqx "btrfs-scrub-${name}" <<<"${btrfs_timers}"
    grep -Fqx "ConditionPathIsMountPoint=${path}" <<<"${unit}"
    grep -Fqx "RequiresMountsFor=${path}" <<<"${unit}"
    grep -Fq -- "btrfs scrub start -B ${path}" <<<"${unit}"
    grep -Fqx "OnCalendar=${btrfs_dates}" <<<"${timer}"
    grep -Fqx "AccuracySec=${btrfs_accuracy}" <<<"${timer}"
    grep -Fqx 'Persistent=true' <<<"${timer}"
    grep -Fqx "RandomizedDelaySec=${btrfs_delay}" <<<"${timer}"
    echo "    OK btrfs-scrub-${name} (${path})"
  done
else
  echo "    btrfs scrub disabled"
fi

echo "==> Cache cleanup"
cache_cleanup_enabled="$("${NIX[@]}" eval --json \
  '.#homeConfigurations."demian@arch".config.my.maintenance.cacheClean.enable')"

if [[ "${cache_cleanup_enabled}" == "true" ]]; then
  "${NIX[@]}" eval \
    '.#homeConfigurations."demian@arch".config.systemd.user.timers' \
    --apply 'timers:
      if builtins.hasAttr "cache-cleanup" timers then
        true
      else
        throw "missing cache-cleanup timer"'

  cache_cleanup_script="$("${NIX[@]}" eval --raw \
    '.#homeConfigurations."demian@arch".config.home.file' \
    --apply 'files: files.".local/bin/cache-cleanup".source')"
  sh -n "${cache_cleanup_script}"
  echo "    OK cache-cleanup"
else
  echo "    cache-cleanup disabled"
fi

echo
echo "Checks OK"
