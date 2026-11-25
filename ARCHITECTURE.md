# Architecture

This document explains how the repo is put together, why each decision was made, and how to extend it without breaking the model.

## Goals

- **Arch Linux** remains the base system: kernel, drivers, bootloader, systemd, and system packages.
- **Home Manager standalone** manages the userland: user packages, dotfiles, shell, fonts, and scripts.
- **system-manager** manages part of `/etc` and systemd units.
- **The repo is the source of truth** for everything editable. What can be linked is linked; what cannot is documented as an exception.

### Non-goals

- Replacing Arch with NixOS.
- Managing `/boot`, the kernel, or drivers with Nix.
- Managing all of `/etc`: only the declared files.
- Managing Neovim, Steam, or AUR apps with Nix.
- Storing secrets in the repo.

## Layers

| Layer | Tool | What it manages |
|---|---|---|
| Base system | `pacman` | kernel, firmware, bootloader, systemd, Hyprland, Kitty, zsh, Neovim, CUPS |
| Userland | Home Manager | user packages, dotfiles, packs, fonts, scripts |
| `/etc` | system-manager | greetd, keyboard, network, zram, `environment`, and units |
| Orchestration | `flake.nix` / `flake.lock` | Home Manager, system-manager, and nixpkgs versions |

## Edit flow

| Change | What to do |
|---|---|
| A dotfile in `.config/` | Edit the file; the symlink already points to the repo |
| A script in `.local/bin/` | Edit the file; the symlink already points to the repo |
| A user package | Edit `home/packs/<pack>/` and run `home-manager switch` |
| An active pack | Edit `packs.nix` and run `home-manager switch` |
| A `/etc` file | Edit `etc/...`, declare it in `system/*.nix`, and run `system-manager switch` |
| The bootstrap | Edit `bootstrap/` and test in a VM |

## Symlink model

`home/modules/dotfile.nix` defines:

```nix
options.my.dotfilesDir = lib.mkOption {
  type = lib.types.str;
  default = "${config.home.homeDirectory}/dotfiles";
};

options.my.dotfile = lib.mkOption {
  type = lib.types.raw;
  default = path:
    config.lib.file.mkOutOfStoreSymlink "${config.my.dotfilesDir}/${path}";
};
```

`mkOutOfStoreSymlink` creates a direct link to the repo, not a copy in the **Nix store** (`/nix/store`, the directory where Nix keeps immutable packages and files).

Consequences:

- Editing a dotfile or script does not require `home-manager switch`.
- The repo cannot move without updating `my.dotfilesDir`.
- The Nix garbage collector does not delete the repo, because the link does not point to the store.
- Only what is declared in the modules is linked; not all of `$HOME` is managed.

### Exceptions

- `~/.config/zsh`: Home Manager generates `.zshrc` and `.zshenv`; only `init.zsh` and `aliases.zsh` are linked.
- `~/.config/fontconfig`: Home Manager generates `fonts.conf`; only `conf.d/50-user.conf` is linked.
- `~/.config/oh-my-posh`: only the theme is linked; the binary and the rest of the config are managed by Home Manager.

## `/etc` model

system-manager takes files from `etc/` and creates symlinks from `/etc` to the Nix store:

```text
/etc/greetd/config.toml -> /nix/store/...-config.toml
```

There is no equivalent to `mkOutOfStoreSymlink`. That is why editing `etc/` **does** require:

```bash
sudo nix run .#system-manager -- switch --flake .#arch --sudo
```

Only the files declared in `system/*.nix` are managed:

- `greetd/config.toml` and `greetd/start-hyprland`
- `vconsole.conf` and `X11/xorg.conf.d/00-keyboard.conf`
- `NetworkManager/conf.d/10-iwd.conf`
- `systemd/network/20-ethernet.network`, `20-wlan.network`, `20-wwan.network`
- `systemd/zram-generator.conf`
- `environment`
- units and `tmpfiles.d` added by system-manager

The rest of `/etc` belongs to Arch or is configured manually.

The network configs use `replaceExisting = true` so the first switch can replace files that already exist. `/etc` backups are stored under `/var/backups/nix-*` and restored with `bootstrap/restore-etc.sh`.

`/boot` and systemd-boot are out of scope: they are managed manually.

## Pack system

- `core` is always imported.
- `packs.nix` decides which user packs are active.
- `lib/packs.nix` contains the list of valid packs; the `enum` type prevents typos.
- Each pack uses `lib.mkIf (builtins.elem "<pack>" config.my.enabledPacks)`.
- `work_flow` is the only conditionally linked file: it exists only when `dev` is active.

Current packs: `core`, `daily`, `dev`, `games`, `hacking`.

### How to add a pack

1. Create `home/packs/mypack/default.nix`:

```nix
{ config, lib, pkgs, ... }:
{
  config = lib.mkIf (builtins.elem "mypack" config.my.enabledPacks) {
    home.packages = with pkgs; [
      # packages
    ];
  };
}
```

2. Add it to `lib/packs.nix`:

```nix
known = [ "daily" "dev" "games" "hacking" "mypack" ];
```

3. Import it in `home/demian.nix`:

```nix
./packs/mypack
```

4. Enable it in `packs.nix` and run `home-manager switch`.

5. Document it in `PACKS.md` and record the change in `CHANGELOG.md`.

## How to extend

### Add a user package

- If it belongs to an existing pack, add it to the matching module.
- If it is cross-cutting and always needed, add it to `home/packs/core/packages.nix`.
- If it belongs to a disabled pack, respect the `mkIf`.

### Add a module

1. Create `home/modules/mymodule.nix`.
2. Import it in `home/demian.nix`.
3. If it links repo files, use `config.my.dotfile`.
4. If it generates files that Home Manager also generates, link only the custom fragment.

### Add a `/etc` file

1. Put the file under `etc/...`.
2. Declare it in `system/<area>.nix` with `environment.etc."path".source = ../etc/...;`.
3. If the file already exists and is not a system-manager symlink, consider `replaceExisting = true`.
4. Add it to `managed_etc_files` in `bootstrap/lib.sh` if the bootstrap must back it up.
5. Test with `nix run .#system-manager -- build --flake .#arch` before switching.

### Add an unfree package

`home/demian.nix` uses `allowUnfreePredicate` with a list of names. To add one:

1. Find the name with `lib.getName pkgs.<package>` or from the evaluation error.
2. Add it to the list.
3. Run `home-manager switch`.

### Add a script

1. Create the script in `.local/bin/`.
2. Link it in `home/modules/scripts.nix`.
3. If it depends on a pack, use `lib.optionalAttrs` like `work_flow`.
4. Document its external dependencies (`grim`, `magick`, `playerctl`, etc.).

### Script dependencies

| Script | Depends on |
|---|---|
| `panels.sh` | `grim`, `magick` |
| `power.sh` | `hostnamectl`, battery under `/sys/class/power_supply` |
| `player.sh` | `playerctl` |
| `bluetooth.sh` | `bluetoothctl` |
| `network.sh` | `ip`, `awk` |
| `hdmi-audio` | `pactl` |
| `work_flow` | `kitty`, `lazygit`, `nvim`, `opencode` |

The scripts are symlinks to the repo, not wrappers: they depend on the system `PATH`.

## Exceptions

| Topic | Decision |
|---|---|
| Neovim | Stays independent, with `vim.pack` and Mason; not managed by Nix |
| Steam | Stays in pacman due to 32-bit, FHS, and drivers; requires `multilib` |
| Dolphin | Stays in pacman for KDE/KIO integration |
| Zotero | Stays in AUR because nixpkgs pulls in an insecure Firefox ESR |
| Zoom | Stays in AUR because the nixpkgs package is broken |
| CUPS / HPLIP / reflector | Stay in pacman; CUPS is enabled separately |
| Orphaned pacman packages | Not cleaned up; a format is planned |
| GPU | Home Manager uses `non-nixos-gpu-setup`; it is already applied |
| `/boot` | Manual; not managed by Nix |

## Flake

Inputs:

- `nixpkgs`: `nixos-unstable`.
- `home-manager`: `master`, following the flake's nixpkgs.
- `system-manager`: `main`, following the flake's nixpkgs.

Outputs:

- `homeConfigurations."demian@arch"`: user configuration.
- `systemConfigs.arch`: `/etc` configuration.
- `packages.x86_64-linux.home-manager` and `system-manager`: CLIs pinned to `flake.lock`.
- `formatter.x86_64-linux`: `nixfmt`.

`flake.lock` pins the versions. The bootstrap uses `nix run .#home-manager` and `nix run .#system-manager`, not `master`/`main` directly.

## Updates and rollback

```bash
nix flake update
./bootstrap/check.sh
nix run .#home-manager -- switch --flake .#demian@arch -b backup
sudo nix run .#system-manager -- switch --flake .#arch --sudo
```

- `home.stateVersion` is not the package version. Keep it at `26.05` and only change it following the Home Manager release notes.
- Home Manager has rollback: `home-manager generations` and `home-manager switch --rollback`.
- system-manager has no rollback: the `/etc` backups are the safety net.
- `nix-collect-garbage -d` deletes old generations and unreferenced packages. It does not delete the repo.

## Network

Two modes:

- **home**: `iwd` + `systemd-networkd`.
- **university**: `NetworkManager` with the `iwd` backend.

```bash
./bootstrap/net-mode.sh status
sudo ./bootstrap/net-mode.sh home
sudo ./bootstrap/net-mode.sh university
```

The change is persistent: it enables/disables the matching services.

On a fresh install, `archinstall` may leave NetworkManager active. The bootstrap does not force the mode; after logging in, run `sudo ./bootstrap/net-mode.sh home` and connect the Wi-Fi with `iwctl` if needed.

## Validation

`bootstrap/check.sh` validates:

- syntax of every script in `bootstrap/`;
- git whitespace;
- presence of the main documents;
- `nix flake check`;
- Home Manager and system-manager evaluation.

The real test is a VM install following `INSTALL.md`. The current validation state is in `README.md`.

## Branch and merge

- Working branch: `nix-migration`.
- `main` stays untouched.
- `INSTALL.md` clones `nix-migration` until the merge happens.
- Before merging: VM test, real reboot, and CUPS. The P4 documentation is done.
