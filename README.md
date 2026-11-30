# Dotfiles + Nix (Arch Linux)

Personal Arch Linux setup with a split of responsibilities:

- **Arch Linux + pacman**: kernel, drivers, bootloader, systemd, and system-coupled apps.
- **Home Manager**: user packages, dotfiles, fonts, shell, and scripts.
- **system-manager**: selected `/etc` files and systemd units.
- **Vim**: base editor from the `core` pack.
- **Neovim**: optional editor from the `dev` pack; plugins and lock stay with `vim.pack`.

## Requirements

- Arch Linux `x86_64` with **systemd-boot**.
- User `demian` with sudo. The repo expects `/home/demian/dotfiles`.
- Internet connection during installation.
- At least **30 GB** of free disk space.
- `git` to clone the repo.

If the user or path is different, adjust `home/demian.nix`, `my.dotfilesDir`,
`USER_NAME` in `bootstrap/arch.sh`, and the `my.maintenance.nixGc.users`
entries in the system configuration.

## Install

1. Install Arch with `archinstall`:

   | Option | Value |
   |---|---|
   | Profile | `minimal` or `server`, no desktop |
   | Bootloader | `systemd-boot` |
   | Audio | `pipewire` |
   | User | `demian`, with sudo |
   | Extra package | `git` |

2. Clone the repo and run the bootstrap:

   ```bash
   sudo pacman -S --needed git
   git clone -b nix-migration https://github.com/schiz0idcat/dotfiles.git /home/demian/dotfiles
   cd /home/demian/dotfiles
   sudo ./bootstrap/arch.sh
   sudo pacman -Syu
   sudo ./bootstrap/packs-sync.sh
   ```

3. Reboot:

   ```bash
   sudo reboot
   ```

The bootstrap installs the pacman base packages, enables Nix, iwd, Bluetooth,
reflector, paccache, and greetd, writes `auto-optimise-store` to
`/etc/nix/nix.conf`, backs up the `/etc` files it replaces, and applies Home
Manager + system-manager. `packs-sync.sh` then installs the pacman packages
declared by the active packs.

If Steam is skipped because the package databases are stale, run
`sudo pacman -Syu` and rerun `sudo ./bootstrap/packs-sync.sh`; see the
Toggling `games` section.

If `archinstall` left NetworkManager active and you want iwd + systemd-networkd:

```bash
sudo ./bootstrap/net-mode.sh home
iwctl
```

Connect the Wi-Fi from `iwctl`.

## Package management

Packages are split into packs. `core` is always active; the rest are optional.
Nix packages are applied by Home Manager. Pacman packages declared by packs are reconciled by `bootstrap/packs-sync.sh`.

| Pack | Purpose |
|---|---|
| `core` | WM, shell, terminal, Vim, base CLI, fonts |
| `daily` | browser, multimedia, office, productivity |
| `dev` | languages, compilers, databases, dev tools, Neovim |
| `games` | minigalaxy and Steam (pacman) |
| `university` | Zotero (pacman) |
| `work` | Zoom (Nix) |
| `hacking` | categories only, no packages yet |

Enable or disable packs in `packs.nix`:

```nix
{
  my.enabledPacks = [
    "daily"
    "dev"
    "games"
    "university"
    "work"
    # "hacking"
  ];
}
```

Then apply Nix packages and reconcile external managers:

```bash
nix run .#home-manager -- switch --flake .#demian@arch -b backup
sudo nix run .#system-manager -- switch --flake .#arch --sudo
sudo ./bootstrap/packs-sync.sh --dry-run
sudo ./bootstrap/packs-sync.sh
```

`packs-sync.sh` tracks packages it installed in `/var/lib/dotfiles-packs`.
Packages already installed before the first sync are left alone unless `--adopt` is used.

`packs.nix` also drives `/etc/pacman.conf`: the `games` pack requires
`multilib` through `systemRepos` in `lib/packs.nix`. system-manager derives
`my.requiredSystemRepos` from that metadata, generates a pacman.conf with
`[multilib]` active or commented, and links it to `/etc/pacman.conf`.

Repository blocks live in `system/pacman.nix` (`repoBlocks`) with their text in
`etc/pacman.conf.<repo>` and `etc/pacman.conf.<repo>.disabled`. To add another
system repo, add both fragments, register them in `repoBlocks`, and add the repo
to the `systemRepos` entry of the pack that needs it.

`my.packPackages` is for packages whose manager is explicit: pacman or Nix.
Nix-only packages can stay in the pack's `home.packages`. `core` is always
active and can use descriptors too.

Packs are auto-imported from `lib/packs.nix`; each pack is a directory
`home/packs/<pack>/default.nix`. Add the name to `known` in `lib/packs.nix`
and create that file. Pack modules gate on `config.my.packEnabled.<pack>`.
The reconciler reads the derived `my.pacmanPackageNames` list; don't edit it
directly.

`./bootstrap/check.sh` evaluates every pack individually through the flake
checks, including a `core`-only configuration. The flake also evaluates the
system configuration with `games` enabled and disabled, so the generated
`pacman.conf` is tested in both multilib states.

### Toggling `games`

Enabling `games`:

1. Add `"games"` to `packs.nix`.
2. Enable multilib:
   ```bash
   sudo nix run .#system-manager -- switch --flake .#arch --sudo
   ```
3. Sync the package databases:
   ```bash
   sudo pacman -Syu
   ```
4. Apply Home Manager:
   ```bash
   nix run .#home-manager -- switch --flake .#demian@arch -b backup
   ```
5. Install Steam:
   ```bash
   sudo ./bootstrap/packs-sync.sh --dry-run
   sudo ./bootstrap/packs-sync.sh
   ```

Disabling `games`:

1. Remove `"games"` from `packs.nix`.
2. Apply Home Manager (removes minigalaxy).
3. Remove Steam while multilib is still enabled:
   ```bash
   sudo ./bootstrap/packs-sync.sh --dry-run
   sudo ./bootstrap/packs-sync.sh
   ```
4. Comment the multilib block:
   ```bash
   sudo nix run .#system-manager -- switch --flake .#arch --sudo
   ```

If Steam was installed before the first sync and was not adopted with
`--adopt`, `packs-sync.sh` will not remove it. Adopt it first or remove it
manually.

Where things live:

| What | Where |
|---|---|
| A user package | `home/packs/<pack>/` |
| Always-on packages | `home/packs/core/packages.nix` |
| Active packs | `packs.nix` |
| Pack module | `home/packs/<pack>/default.nix` (auto-imported) |
| Package descriptor of a pack | that pack's module, under `my.packPackages` (`manager` + `package`) |
| System repo required by a pack | `systemRepos` in `lib/packs.nix`, consumed by `system/packs.nix` |
| pacman config | `etc/pacman.conf` + `etc/pacman.conf.multilib*`; `/etc/pacman.conf` is a system-manager symlink |
| System packages | `bootstrap/pacman-base.txt` |
| A `/etc` file | `etc/...` + `system/*.nix` |
| A dotfile | `.config/...` |
| A script | `.local/bin/...` |

`work_flow` is only linked when the `dev` pack is active.

## Layout

```text
.config/        -> ~/.config
.local/bin/     -> ~/.local/bin (file by file)
.local/share/   -> ~/.local/share
etc/            -> /etc (declared in system/*.nix; pacman.conf is generated)

bootstrap/      installation, maintenance, checks, network, /etc restore
home/           Home Manager modules and packs
system/         system-manager modules
packs.nix       active packs
flake.nix       inputs and flake outputs
```

## Maintenance

```bash
# Update and validate
nix flake update
./bootstrap/check.sh
nix run .#home-manager -- switch --flake .#demian@arch -b backup
sudo nix run .#system-manager -- switch --flake .#arch --sudo
sudo pacman -Syu
sudo ./bootstrap/packs-sync.sh --dry-run
sudo ./bootstrap/packs-sync.sh

# Home Manager rollback
home-manager generations
home-manager switch --rollback

# Cache inspection (the timers below run weekly)
paccache -d
nix-collect-garbage --dry-run
```

Cache and generation cleanup is automated by systemd timers:

- `paccache.timer` keeps the three most recent versions of each package in
  `/var/cache/pacman/pkg`.
- `nix-gc-<user>.timer` runs as each configured user, deletes Nix and Home
  Manager generations older than the configured retention (14 days by
  default), and collects unreachable store paths.
- `cache-cleanup.timer` runs weekly in the user session and removes
  regenerable Brave and Spotify caches, skipping applications that are
  running.
- `btrfs-scrub-<mount>.timer` runs monthly on each configured btrfs mount.

The GC users, their home/state directories and retention, plus the package,
schedule, and random delay are configurable through `my.maintenance.nixGc` in
the system configuration. The cache cleanup schedule is configurable through
`my.maintenance.cacheClean.dates`. The btrfs scrub mounts, schedule, and
random delay are configurable through `my.maintenance.btrfsScrub`. The default
is the `demian` user; setting `users` replaces that default, so configure all
desired users explicitly:

```nix
my.maintenance.nixGc.users = {
  demian.home = "/home/demian";
  alice = {
    home = "/home/alice";
    retention = "30d";
  };
};
```

### Application caches

Brave's HTTP disk cache is capped at 1 GiB through
`home/packs/daily/default.nix` (`commandLineArgs = "--disk-cache-size=1073741824"`).
The separate `Code Cache` directory is removed by the weekly cleanup.

The cleanup script can be run manually:

```bash
~/.local/bin/cache-cleanup --dry-run
~/.local/bin/cache-cleanup
~/.local/bin/cache-cleanup --aggressive
```

`--aggressive` also removes Spotify's `Data` directory, which contains offline
audio. It is not used by the timer. Both Brave and Spotify are skipped if they
are running.

### Filesystem

Btrfs scrub is declarative through `my.maintenance.btrfsScrub`. By default it
scrubs `/` monthly with low I/O priority and a persistent timer. Setting
`mounts` replaces that default, so list every mount explicitly:

```nix
my.maintenance.btrfsScrub.mounts = {
  root.path = "/";
  home.path = "/home";
};
```

Do not enable `fstrim.timer` on this setup: the root filesystem already uses
`discard=async`. Check scrub results with:

```bash
sudo btrfs scrub status /
```

The bootstrap writes `auto-optimise-store = true`, installs `pacman-contrib`,
and enables `paccache.timer`. On an existing install, run the idempotent
maintenance setup:

```bash
sudo ./bootstrap/maintenance.sh
```

Then apply system-manager to install the `nix-gc-<user>` and btrfs scrub
timers:

```bash
sudo nix run .#system-manager -- switch --flake .#arch --sudo
```

Run `sudo nix store optimise` once to deduplicate an existing store.

Pacman orphans are not removed automatically. Review them before removing:

```bash
pacman -Qdt
# after reviewing, remove only the packages you choose:
sudo pacman -Rns package1 package2
sudo pacdiff
```

Flatpak is not used by this setup, so no Flatpak cache cleanup is configured.

system-manager has no rollback. Backups live under `/var/backups/nix-*` and can be restored with:

```bash
sudo ./bootstrap/restore-etc.sh --list
sudo ./bootstrap/restore-etc.sh /var/backups/nix-...
```

`/etc/pacman.conf` is backed up by system-manager as
`/etc/pacman.conf.system-manager-backup` before it is replaced by the symlink.
The bootstrap backup script does not include it. `verify_system` compares
`/etc/pacman.conf` with the generated configuration, so a pending
system-manager switch is reported as drift.

After a pacman upgrade, check for `/etc/pacman.conf.pacnew`. If it exists,
merge the upstream changes into `etc/pacman.conf`, delete the `.pacnew`, and
run system-manager switch. `NoUpgrade = etc/pacman.conf` keeps the symlink
intact during package upgrades.

Switch network modes with:

```bash
./bootstrap/net-mode.sh status
sudo ./bootstrap/net-mode.sh home
sudo ./bootstrap/net-mode.sh university
```

## Notes

- Hyprland, Kitty, zsh, CUPS, HPLIP, reflector, and pacman-contrib stay in pacman; Steam is pacman but declared by the `games` pack.
- Zotero is in `extra`; Zoom is provided by Nix from the `work` pack.
- Unfree Nix packages declared by a pack must also be listed in `nixpkgs.config.allowUnfreePredicate` in `home/demian.nix`.
- Steam requires `[multilib]`; the `games` pack enables it through `systemRepos`. After toggling `games`, run system-manager switch and `sudo pacman -Syu` before `packs-sync.sh`.
- Vim is the core fallback; Neovim comes from `dev` and its wrapper provides `tree-sitter`, `git`, `curl`, and `ripgrep` for `vim.pack` and plugins.
- `EDITOR`/`VISUAL` point to `nvim` when `dev` is enabled, otherwise to `vim`.
- All `~/.bash*` files are removed on switch, including `.bash_history`; zsh history lives under `~/.local/state/zsh`.
- Luciole needs GVfs for trash and remote folders: `sudo pacman -S gvfs`.
- CUPS is installed but the service is off: `sudo systemctl enable --now cups`.
- Brave uses the FileChooser portal: `.config/xdg-desktop-portal/hyprland-portals.conf` selects Luciole, and Luciole's upstream `FileManager1` service is linked as `org.freedesktop.FileManager1.service` for "Show in folder". After editing the portal config, run `systemctl --user restart xdg-desktop-portal.service`.
- The dark system theme is set with Home Manager's `gtk` and `qt` modules (`home/modules/theme.nix`); Hyprland propagates `QT_QPA_PLATFORMTHEME` from `.config/hypr/config/enviroment.lua`, so run `hyprctl reload` after changing it.
- `/boot` and systemd-boot are managed manually.
- `nixpkgs` follows `nixos-unstable`; updating can bring large changes.
- Secrets are not stored in this repo.
