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
Home Manager applies Nix packages. `bootstrap/packs-sync.sh` reconciles pacman
packages derived by system-manager.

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

Or use the wrapper, which validates first and runs the same steps in order:

```bash
./bootstrap/apply.sh
./bootstrap/apply.sh --sync   # also run `pacman -Syu` (needed after adding a repo)
```

`packs-sync.sh` tracks packages it installed in `/var/lib/dotfiles-packs`.
Packages already installed before the first sync are left alone unless `--adopt` is used.

### Units and capabilities

A package with system prerequisites, or any package installed by pacman, is a
**unit** under `lib/units/{nix,pacman}/`. A unit may require **capabilities**
from `lib/capabilities/` and may declare what it **provides**. Capabilities are
implemented by provider modules in `system/providers/` and `home/providers/`;
the resolver never knows what a repo, PAM line, or systemd unit is.

- `lib/packs/default.nix` composes units into packs.
- `lib/resolver.nix` turns active packs into active units, capabilities and
  selected capability providers.
- `lib/graph-module.nix` contains the options/config shared by Home Manager and
  system-manager.
- `system/packs-module.nix` exposes the system provider inputs
  (`my.systemPreconditions`, `my.requiredPaths`, `my.managedEtc`).
- `system/apply-state.nix` exposes `my.applyState`, the single JSON snapshot
  consumed by bootstrap scripts.
- `home/packs-module.nix` builds the active Nix units for Home Manager.
- `system/providers/*.nix` and `home/providers/*.nix` use the provider contract
  in `lib/provider.nix`.

Example: Steam requires multilib.

```nix
# lib/units/pacman/steam.nix
{
  package = "steam";
  requires = [ "multilib" ];
}
```

```nix
# lib/packs/default.nix
units.games = [ "steam" ];
```

`lib/capabilities/multilib.nix` declares the capability, and
`system/providers/multilib.nix` enables the `[multilib]` repository. When
`games` is active, Steam is active, multilib is required, and the repository is
enabled. When `games` is disabled, Steam disappears and multilib is disabled
automatically.

Spotifast follows the same path: `lib/units/nix/spotifast.nix` requires
`secret-service`. The capability lists `gnome-keyring` as its provider, and the
unit declares `provides = [ "secret-service" ]`.
`system/providers/secret-service.nix` adds the auth, session and password PAM
lines; `system/pam.nix` renders `/etc/pam.d/greetd`.

To add a package:

- No prerequisites → add it to the pack's `home.packages`.
- Prerequisites or pacman → create a unit and add its name to the pack's
  `units` list in `lib/packs/default.nix`.

A Nix unit build receives `{ pkgs, inputs, config }` and returns a derivation.

To add a capability:

1. Create `lib/capabilities/<name>.nix` with `providers` and/or `requires`.
2. Create one or more units that declare `provides = [ "<name>" ]`.
3. Create `system/providers/<name>.nix` and/or `home/providers/<name>.nix`
   using `lib/provider.nix`.
4. Require it from a unit with `requires = [ "<name>" ];`.

A provider file looks like this:

```nix
import ../../lib/provider.nix {
  capability = "multilib";
  description = "Enable the multilib pacman repository";
  effects = { lib, ... }: {
    my.requiredSystemRepos = [ "multilib" ];
  };
}
```

`lib/validate/` rejects unknown fields, unknown units/capabilities, providers
that do not match their capability, orphan units/capabilities and effect
capabilities without a provider. Providers that contribute ordered lines can
use `lib.mkBefore`/`lib.mkAfter` on the list option.

A capability may list several providers. The resolver prefers a provider that
is already active, otherwise the first one. Each implementation needs its own
provider module unless a generic provider covers the whole capability.

### Shell state API

Bootstrap scripts consume one JSON snapshot instead of multiple Nix options:

```bash
state="$(eval_apply_state)"
jq -r '.pacmanPackages[]' <<<"$state"
jq -r '.managedEtc[]' <<<"$state"
```

`my.applyState` is internal and read-only. It contains the active graph,
selected providers, pacman packages, required repos, managed `/etc` files and
their text, system preconditions, required paths, and the PAM path. The text is
only for non-secret managed files; do not add credential files to
`my.managedEtc`.

`jq` is a system CLI package from `bootstrap/pacman-base.txt`, so the scripts
work before Home Manager has been applied. `bootstrap/apply.sh` ensures it is
installed before running the checks.

### PAM contract

Provider lines are PAM fragments without the section prefix. For example:

```nix
my.pam.auth = [ "optional pam_gnome_keyring.so" ];
my.pam.session = [ "optional pam_gnome_keyring.so auto_start" ];
my.pam.password = [ "optional pam_gnome_keyring.so" ];
```

`lib/pam.nix` validates the control keyword, module name and arguments before
the file is generated. It also derives required module files: a bare
`pam_foo.so` means `/usr/lib/security/pam_foo.so`, and an absolute path is kept.
The derived paths are added to `my.requiredPaths` automatically.

`my.pam` supports the four standard sections: `auth`, `account`, `password` and
`session`.

Repository blocks are auto-discovered from `etc/pacman.conf.<repo>` and
`etc/pacman.conf.<repo>.disabled`. To add a system repo, add both fragments and
require it from a capability provider; no central `repoBlocks` edit is needed.

Pack modules live in `home/packs/<pack>/default.nix` and are auto-imported from
`lib/packs/default.nix`. Add the name to `known` and create that file. Pack
modules gate on `config.my.packEnabled.<pack>`. `home/demian.nix` asserts that
the pack directories match `packs.always ++ packs.known` and that every pack has
a `default.nix`. The reconciler reads the derived `my.pacmanPackages` list;
don't edit it directly.

`./bootstrap/check.sh` evaluates every pack individually through the flake
checks, including a `core`-only configuration and a system check for every pack.
The flake also validates the resolver and the schema with synthetic graphs in
`lib/selftest.nix`, and checks the generated `pacman.conf` and PAM config.
`check.sh` also exercises the pacman state helpers and runs `shellcheck` when it
is installed.

### System preconditions and managed files

Providers can require content in a managed file without teaching the scripts
about a specific capability. `system/pam.nix` publishes the exact PAM lines it
renders as `my.systemPreconditions`, and `packs-sync.sh` verifies them before
installing packages. `my.requiredPaths` lets a provider require a regular file to exist after
package installation. PAM module paths are derived automatically; providers
only need to add this for non-PAM files.

`my.managedEtc` lists the text files system-manager owns; `check.sh`,
`verify_system` and the flake checks compare or inspect them generically.
`NoUpgrade` entries in `pacman.conf` are generated from `my.managedEtc`, so
`/etc/pacman.conf` and `/etc/pam.d/greetd` stay managed across package upgrades.

### Toggling `games`

Enabling `games`:

1. Add `"games"` to `packs.nix`.
2. Apply with database sync: `./bootstrap/apply.sh --sync`. system-manager
   enables multilib before `packs-sync.sh` installs Steam.

Disabling `games`:

1. Remove `"games"` from `packs.nix`.
2. Run `packs-sync.sh` to remove Steam while multilib is still enabled, then
   run system-manager to disable multilib. Or run the normal sequence and let
   `packs-sync.sh` remove Steam afterwards.

If Steam was installed before the first sync and was not adopted with
`--adopt`, `packs-sync.sh` will not remove it. Adopt it first or remove it
manually.

Where things live:

| What | Where |
|---|---|
| A Nix unit | `lib/units/nix/<name>.nix` |
| A pacman unit | `lib/units/pacman/<name>.nix` |
| A capability contract | `lib/capabilities/<name>.nix` |
| Provider contract helper | `lib/provider.nix` |
| PAM line validator | `lib/pam.nix` |
| A system effect | `system/providers/<name>.nix` |
| A home effect | `home/providers/<name>.nix` |
| Pack → units | `units` in `lib/packs/default.nix` |
| A plain Nix package | the pack module, under `home.packages` |
| Active packs | `packs.nix` |
| Pack module | `home/packs/<pack>/default.nix` (auto-imported) |
| Shared graph options | `lib/graph-module.nix` |
| System graph options | `system/packs-module.nix` |
| Shell JSON snapshot | `my.applyState` from `system/apply-state.nix` |
| Home graph options | `home/packs-module.nix` |
| pacman packages | derived `my.pacmanPackages` in system-manager; installed by `packs-sync.sh` |
| pacman config | `etc/pacman.conf` + auto-discovered `etc/pacman.conf.<repo>*`; `/etc/pacman.conf` is a system-manager symlink |
| PAM config | `etc/pam.d/greetd` template + `system/pam.nix`; `/etc/pam.d/greetd` is a system-manager symlink |
| System preconditions | `my.systemPreconditions`, checked by `packs-sync.sh`, `check.sh` and flake checks |
| Required regular files after install | `my.requiredPaths`, checked by `packs-sync.sh` |
| Managed `/etc` files | `my.managedEtc`, generated `NoUpgrade` entries and `verify_system` comparisons |
| Pack expectations | `lib/expectations.nix` (tests only, exact sets) |
| Validation modules | `lib/validate/` |
| Path validation | `lib/state-validation.nix` |
| Bootstrap tool deps | `bootstrap/deps.sh` (`ensure_jq`) |
| Pacman state helpers | `bootstrap/pacman-state.sh` |
| System packages | `bootstrap/pacman-base.txt` (includes `jq`) |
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

bootstrap/      installation, maintenance, checks, deps, preflight, state, network
home/           Home Manager modules, packs and home providers
system/         system-manager modules, providers, apply-state and pack module
lib/            shared registries, graph, resolver, validation and helpers
lib/packs/      pack -> unit composition
lib/units/      installable units grouped by manager
lib/capabilities/  capability contracts
lib/validate/   split validation modules
lib/providers.nix  provider registries used by validation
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
The bootstrap backup script does not include it. `verify_system` compares every
file in `my.managedEtc` with the generated configuration, so a pending
system-manager switch is reported as drift.

After a pacman upgrade, check for `/etc/pacman.conf.pacnew`. If it exists,
merge the upstream changes into `etc/pacman.conf`, delete the `.pacnew`, and
run system-manager switch. The generated `NoUpgrade` entries keep the managed
symlinks intact during package upgrades.

`/etc/pam.d/greetd` is also managed and protected by `NoUpgrade`. Review its
template when the `greetd` package changes its PAM stack; the automatic upgrade
will not merge that file for you.

Switch network modes with:

```bash
./bootstrap/net-mode.sh status
sudo ./bootstrap/net-mode.sh home
sudo ./bootstrap/net-mode.sh university
```

## Notes

- Hyprland, Kitty, zsh, CUPS, HPLIP, reflector, and pacman-contrib stay in pacman; Steam is pacman but declared by the `games` pack as a pacman unit.
- Zotero is in `extra` and is a pacman unit in the `university` pack; Zoom is provided by Nix from the `work` pack.
- Spotifast is the Spotify client installed by the `daily` pack; the official Spotify package is not installed. Playback requires Spotify Premium. Its `secret-service` capability selects the `gnome-keyring` provider unit and enables the PAM lines needed to remember the Spotify login and Soloist key.
- After enabling `secret-service`, log out and back in once so PAM starts and unlocks `gnome-keyring`.
- `my.buildProfile = "low-memory"` disables Spotifast's test build and limits Cargo jobs for this host. Set it to `"default"` on machines with enough RAM.
- Unfree Nix packages declared by a pack must also be listed in `nixpkgs.config.allowUnfreePredicate` in `home/demian.nix`.
- Steam requires `[multilib]`; the `steam` unit requires the `multilib` capability, and `system/providers/multilib.nix` enables the repository automatically when the `games` pack is active.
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
