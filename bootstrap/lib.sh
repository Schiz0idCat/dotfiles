#!/usr/bin/env bash
#
# Functions shared by bootstrap/arch.sh and bootstrap/p0-system.sh.
# Do not run directly: source it.
#
set -euo pipefail

SYSTEM_MANAGER_PACKAGE="system-manager"
NIX=(nix --extra-experimental-features 'nix-command flakes')
export NIX_CONFIG='experimental-features = nix-command flakes'

require_root() {
  if [[ ${EUID} -ne 0 ]]; then
    echo "Run this script with sudo/root." >&2
    exit 1
  fi
}

require_command() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "ERROR: required command not found: $1" >&2
    echo "Install it with: sudo pacman -S $1" >&2
    exit 1
  fi
}

# Evaluate flakes as the repository owner when running under sudo/root, to
# avoid Git safe.directory issues with user-owned repositories.
nix_eval() {
  local eval_user="${SUDO_USER:-}"

  if [[ -z "${eval_user}" ]] && (( EUID == 0 )) && [[ -n "${REPO_DIR:-}" ]]; then
    eval_user="$(stat -c %U "${REPO_DIR}")"
  fi

  if [[ -n "${eval_user}" && "${eval_user}" != "root" ]]; then
    sudo -u "${eval_user}" -H "${NIX[@]}" eval "$@"
  else
    "${NIX[@]}" eval "$@"
  fi
}

eval_apply_state() {
  nix_eval --json "${REPO_DIR}#systemConfigs.arch.config.my.applyState"
}

# Configure /etc/nix/nix.conf for flakes and store optimisation.
configure_nix() {
  local backup_dir=$1
  local conf=/etc/nix/nix.conf

  mkdir -p /etc/nix
  if [[ -f "${conf}" ]]; then
    cp -a "${conf}" "${backup_dir}/nix.conf"
  else
    : > "${conf}"
  fi

  if ! grep -Eq '^experimental-features.*(nix-command.*flakes|flakes.*nix-command)' "${conf}" 2>/dev/null; then
    printf '\nexperimental-features = nix-command flakes\n' >> "${conf}"
    echo "    flakes enabled in ${conf}"
  fi

  if ! grep -Eq '^[[:space:]]*auto-optimise-store[[:space:]]*=' "${conf}" 2>/dev/null; then
    printf '\nauto-optimise-store = true\n' >> "${conf}"
    echo "    auto-optimise-store enabled in ${conf}"
  fi
}

managed_etc_files() {
  # Files managed with replaceExisting are intentionally not listed here:
  # system-manager replaces them during the switch, so the system keeps valid
  # config at all times. verify_system checks their content afterwards.
  printf '%s\n' \
    /etc/greetd/config.toml \
    /etc/greetd/start-hyprland \
    /etc/vconsole.conf \
    /etc/X11/xorg.conf.d/00-keyboard.conf \
    /etc/NetworkManager/conf.d/10-iwd.conf \
    /etc/systemd/network/20-ethernet.network \
    /etc/systemd/network/20-wlan.network \
    /etc/systemd/network/20-wwan.network \
    /etc/systemd/zram-generator.conf \
    /etc/environment
}

backup_managed_etc() {
  local backup_dir=$1
  local file dest

  mkdir -p "${backup_dir}"
  while IFS= read -r file; do
    if [[ -e "${file}" || -L "${file}" ]]; then
      dest="${backup_dir}/$(echo "${file}" | sed 's|/|_|g')"
      cp -a "${file}" "${dest}"
      rm -f "${file}"
      echo "    backed up and removed: ${file}"
    fi
  done < <(managed_etc_files)
}

build_system() {
  local repo_dir=$1
  "${NIX[@]}" run "${repo_dir}#${SYSTEM_MANAGER_PACKAGE}" -- \
    build --flake "${repo_dir}#arch"
}

switch_system() {
  local repo_dir=$1
  "${NIX[@]}" run "${repo_dir}#${SYSTEM_MANAGER_PACKAGE}" -- \
    switch --flake "${repo_dir}#arch" --sudo
}

switch_login() {
  systemctl disable sddm.service 2>/dev/null || true
  systemctl enable greetd.service
}

setup_gpu() {
  if [[ "${SKIP_GPU:-0}" == "1" ]]; then
    return 0
  fi

  local candidate gpu_setup=""
  for candidate in /nix/store/*-non-nixos-gpu; do
    if [[ -x "${candidate}/bin/non-nixos-gpu-setup" ]]; then
      gpu_setup="${candidate}/bin/non-nixos-gpu-setup"
      break
    fi
  done

  if [[ -n "${gpu_setup}" ]]; then
    echo "==> Configuring GPU for Nix packages"
    if ! "${gpu_setup}"; then
      echo "WARNING: ${gpu_setup} failed; Nix apps may not have acceleration." >&2
    fi
  else
    echo "WARNING: non-nixos-gpu-setup not found; skipping GPU setup." >&2
  fi
}

verify_system() {
  local state managed_etc_raw path expected_text

  require_command jq

  if ! grep -q -- '--cmd /etc/greetd/start-hyprland' /etc/greetd/config.toml; then
    echo "ERROR: /etc/greetd/config.toml is missing --cmd /etc/greetd/start-hyprland" >&2
    return 1
  fi

  if [[ ! -x /etc/greetd/start-hyprland ]]; then
    echo "ERROR: /etc/greetd/start-hyprland does not exist or is not executable" >&2
    return 1
  fi

  if [[ ! -f /etc/NetworkManager/conf.d/10-iwd.conf ]]; then
    echo "ERROR: missing /etc/NetworkManager/conf.d/10-iwd.conf" >&2
    return 1
  fi

  if [[ ! -L /etc/pacman.conf ]]; then
    echo "ERROR: /etc/pacman.conf is not a symlink managed by system-manager" >&2
    return 1
  fi

  if ! pacman-conf --repo-list >/dev/null 2>&1; then
    echo "ERROR: pacman cannot parse /etc/pacman.conf" >&2
    return 1
  fi

  if [[ -n "${REPO_DIR:-}" ]]; then
    if ! state="$(eval_apply_state)"; then
      echo "ERROR: could not evaluate my.applyState" >&2
      return 1
    fi

    managed_etc_raw="$(jq -r '.managedEtc[]' <<<"${state}")"

    while IFS= read -r path; do
      [[ -n "${path}" ]] || continue

      if ! grep -q "NoUpgrade = etc/${path}" /etc/pacman.conf; then
        echo "ERROR: /etc/pacman.conf is missing NoUpgrade = etc/${path}" >&2
        return 1
      fi

      expected_text="$(jq -r --arg path "${path}" '.managedEtcText[$path] // ""' <<<"${state}")"
      if [[ -z "${expected_text}" ]]; then
        echo "ERROR: generated /etc/${path} has no text content" >&2
        return 1
      fi

      if ! cmp -s <(printf '%s\n' "${expected_text}") "/etc/${path}"; then
        echo "ERROR: /etc/${path} does not match the current system configuration" >&2
        echo "Run: sudo nix run .#system-manager -- switch --flake .#arch --sudo" >&2
        return 1
      fi
    done <<<"${managed_etc_raw}"
  fi

  echo "    OK: greetd, start-hyprland, NetworkManager/iwd and managed /etc files"
}
