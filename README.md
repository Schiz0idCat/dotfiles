# Dotfiles + Nix (Arch Linux)

This repo moved from a bash installer to a declarative setup with **Nix**:

- **Home Manager standalone** for the userland, dotfiles, and packs.
- **system-manager** for `/etc` files and systemd units.
- **Arch Linux + pacman** for the base system (kernel, drivers, bootloader, services).
- **Neovim stays independent**: its package and plugins are not managed by Nix.

## Documentation

- [`INSTALL.md`](INSTALL.md): fresh installation and VM test.
- [`ARCHITECTURE.md`](ARCHITECTURE.md): decisions, layers, symlinks, packs, and how to extend the repo.
- [`PACKS.md`](PACKS.md): package taxonomy and decisions.
- [`TROUBLESHOOTING.md`](TROUBLESHOOTING.md): diagnostics and recovery.
- [`CHANGELOG.md`](CHANGELOG.md): history of relevant changes.

## Layout

The repo mirrors `$HOME` for everything that is linked and contains the code that applies that configuration:

```text
.config/        -> ~/.config
.local/bin/     -> ~/.local/bin (file by file)
.local/share/   -> ~/.local/share
etc/            -> /etc (only files declared in system/*.nix)

bootstrap/      installation, checks, network, and /etc restore
home/           Home Manager modules and packs
lib/packs.nix   list of valid packs
system/         system-manager modules
packs.nix       active packs
flake.nix       inputs, Home Manager, and system-manager
flake.lock      pinned input versions
```

Configs and scripts are linked to the repo with `mkOutOfStoreSymlink`, so editing them does not require `home-manager switch`.

Exceptions:

- `~/.config/zsh`: Home Manager generates `.zshrc` and `.zshenv`; only `init.zsh` and `aliases.zsh` are linked.
- `~/.config/fontconfig`: Home Manager generates `fonts.conf`; only `conf.d/50-user.conf` is linked.
- `/etc`: system-manager has no equivalent to `mkOutOfStoreSymlink`; `etc/` is the source, but applying changes requires `system-manager switch`. **Not all of `/etc` is managed**: only the files declared in `system/*.nix`. The rest belongs to Arch or is configured manually.

### Where to edit what

| I want to change… | Go to… |
|---|---|
| A user package | `home/packs/<pack>/` |
| Which packs are active | `packs.nix` |
| A dotfile | `.config/...` |
| A script | `.local/bin/...` |
| A `/etc` file | `etc/...` + `system/*.nix` |
| A service or the login | `system/*.nix` |
| The bootstrap or network | `bootstrap/` |
| The list of valid packs | `lib/packs.nix` |

## Current state

- Working branch: **`nix-migration`**. `main` stays untouched until the merge.
- Bootloader: **systemd-boot** (not GRUB). The old GRUB theme was removed.
- Login: **greetd + tuigreet** active; SDDM removed.
- Network: **iwd** as the main Wi-Fi backend. On this system `systemd-networkd` is active and `NetworkManager` is off; for university, `net-mode.sh university` uses NetworkManager with the iwd backend. The `20-ethernet/wlan/wwan.network` configs are versioned in `etc/systemd/network/` and managed by system-manager. To switch modes, use `bootstrap/net-mode.sh`; do not run both services by hand.
- Current packs: `core` always, `daily` + `dev` + `games` active; `hacking` off.
- Docker: client/plugins only in `dev`; the daemon is handled separately (rootless or manual with `dockerd`).
- Audio: WirePlumber configs are now versioned in `.config/wireplumber/`.

## Commands

```bash
# Home Manager (pinned to flake.lock)
nix run .#home-manager -- switch --flake .#demian@arch -b backup

# system-manager: validate without touching /etc
nix run .#system-manager -- build --flake .#arch

# system-manager
sudo nix run .#system-manager -- switch --flake .#arch --sudo

# Pre-switch checks
./bootstrap/check.sh

# Home Manager rollback
home-manager generations
home-manager switch --rollback

# system-manager has no rollback yet: back up /etc before a switch.
# To deactivate what was applied: sudo nix run .#system-manager -- deactivate

# Cleanup
home-manager expire-generations '-14 days'
nix-collect-garbage -d

# Format
nix fmt
```

Before evaluating the flake, new files must be tracked by git:

```bash
git add .config .local etc flake.nix flake.lock packs.nix lib home system bootstrap ./*.md
```

## P0: apply system-manager and switch the login manager

This section is for an **existing Arch system** with Home Manager already active. On a fresh install, use `bootstrap/arch.sh` (see [`INSTALL.md`](INSTALL.md)).

With Home Manager already active, the rest of P0 is done with:

```bash
sudo ./bootstrap/p0-system.sh
```

The script validates `system-manager build`, backs up/removes the `/etc` files it will take over, applies the switch, verifies greetd/NetworkManager, and disables SDDM. It does not reboot on its own.

If something goes wrong, backups are under `/var/backups/nix-*` and can be restored with:

```bash
sudo ./bootstrap/restore-etc.sh --list
sudo ./bootstrap/restore-etc.sh /var/backups/nix-p0-...
```

## Network: switch between home and university

```bash
./bootstrap/net-mode.sh status          # no root required
sudo ./bootstrap/net-mode.sh home
sudo ./bootstrap/net-mode.sh university
```

`home` uses iwd + systemd-networkd. `university` uses NetworkManager with the iwd backend. The change is persistent: it adjusts which services stay enabled.

## Enabling/disabling packs

Edit `packs.nix`:

```nix
{
  my.enabledPacks = [
    "daily"
    # "dev"
    # "games"
    # "hacking"
  ];
}
```

Then run `home-manager switch` again.

## Bootstrap on a fresh Arch install

`bootstrap/arch.sh` installs the delta list from `bootstrap/pacman-base.txt` with `pacman -S --needed` (without a full upgrade), changes the shell to zsh, enables `nix-daemon`, iwd, Bluetooth, CUPS, reflector, and greetd, enables flakes, validates `system-manager build`, backs up the `/etc` files system-manager will take over, and only then applies Home Manager + system-manager.

It does not force the network mode: it leaves iwd enabled and respects whatever `archinstall` configured. To switch to iwd + systemd-networkd, run `sudo ./bootstrap/net-mode.sh home` after the bootstrap (see [`INSTALL.md`](INSTALL.md)).

**Review it before running it**, especially the part that moves `/etc` files. It is not meant to run on the current system.

`bootstrap/arch.sh` and `bootstrap/p0-system.sh` share `bootstrap/lib.sh`: `/etc` backup, system-manager validation/application, login switch, and GPU setup. They also set `experimental-features` in `/etc/nix/nix.conf`.

The full reinstall guide, including the VM test, is in [`INSTALL.md`](INSTALL.md).

## Validation

Last review: **2026-11-22**.

| Area | Result |
|---|---|
| greetd | Active and enabled; `config.toml` points to `start-hyprland` |
| Audio | PipeWire, PipeWire-Pulse, and WirePlumber active; source and sink present |
| Microphone | Tested without `sof-firmware`: captures audio (mean -40.8 dB, peak -29 dB) |
| GPU | `non-nixos-gpu` applied; OpenGL Intel Mesa 26.3.1 (ADL GT2) |
| Bluetooth | Controller powered on |
| Network | iwd + systemd-networkd active; NetworkManager off |
| VS Code | `1.147.0` from Nix |
| `work_flow` | Present (`dev` pack active) |
| CUPS | Installed but **off**; still needs to be enabled and configured |
| Versioned network | `etc/systemd/network/20-*.network` in the repo; still needs `system-manager switch` |
| Reboot | Still needs a real boot test for greetd |
| VM reinstall | Pending; guide and checklist in `INSTALL.md` |

## Maintenance

```bash
# Update dependencies and validate before applying
nix flake update
./bootstrap/check.sh
nix run .#home-manager -- switch --flake .#demian@arch -b backup

# View and roll back to a previous generation
home-manager generations
home-manager switch --rollback

# Cleanup
home-manager expire-generations '-14 days'
nix-collect-garbage -d
```

system-manager has no rollback. Before changing `/etc`, make a backup with `bootstrap/restore-etc.sh --list` as a reference and keep the backups under `/var/backups/nix-*`.

Update notes:

- `nixpkgs` points to `nixos-unstable`. Updates can bring large changes; do them with a clean repo and commit `flake.lock` separately.
- `home.stateVersion` **is not the package version**. Keep the value the config was created with (`26.05`) and only change it following the Home Manager release notes.
- Unfree packages are allowed by name in `home/demian.nix` (`allowUnfreePredicate`). To add one, see [`ARCHITECTURE.md`](ARCHITECTURE.md).

## Notes

- Hyprland, the portal, Waybar, Wofi, SwayNC, Kitty, zsh, Neovim, and Steam stay in pacman due to system coupling. Nix manages their configuration.
- Dolphin, Zotero, and Zoom also stay in pacman/AUR: Dolphin for KDE/KIO, Zotero because nixpkgs pulls in an insecure Firefox ESR, and Zoom because the nixpkgs package is broken. AUR needs `yay` or another helper.
- Steam is outside the bootstrap because it requires `multilib`; install it manually after enabling it.
- `cups`, `hplip`, and `reflector` are kept: CUPS for printing, HPLIP for the HP printer, and reflector to keep pacman's mirror list updated.
- CUPS is installed but the service is off. To print: `sudo systemctl enable --now cups` and configure the printer.
- The 62 orphaned pacman packages **are not cleaned up**: a format is planned and some may be AUR dependencies.
- `code` from pacman was removed; Microsoft VS Code is installed by the `dev` pack as `vscode`.
- system-manager only touches `/etc` and systemd. `/boot` and systemd-boot remain manual.
- Hyprland/Waybar scripts are linked directly from `.local/bin/` to the repo; `work_flow` is only linked when `dev` is active.
- WirePlumber configs are installed from `.config/wireplumber/`.
- Home Manager on Arch warns that GPU setup is missing for Nix packages. On this system it is already applied (`/run/opengl-driver` exists and `glxinfo` uses Mesa Intel); on a reinstall, `bootstrap/lib.sh` runs it.
- `PACKS.md` is the source of truth for the package taxonomy.
- `bootstrap/check.sh` validates script syntax, git whitespace, documentation presence, the flake, Home Manager, and system-manager before a switch.
- To add a pack, a module, or an unfree package, see [`ARCHITECTURE.md`](ARCHITECTURE.md).
- To diagnose login, network, audio, or CUPS failures, see [`TROUBLESHOOTING.md`](TROUBLESHOOTING.md).
