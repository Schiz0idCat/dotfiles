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

If the user or path is different, adjust `home/demian.nix`, `my.dotfilesDir`, and `USER_NAME` in `bootstrap/arch.sh`.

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
   ```

3. Reboot:

   ```bash
   sudo reboot
   ```

The bootstrap installs the pacman base packages, enables Nix, iwd, Bluetooth, reflector, and greetd, backs up the `/etc` files it replaces, and applies Home Manager + system-manager.

If `archinstall` left NetworkManager active and you want iwd + systemd-networkd:

```bash
sudo ./bootstrap/net-mode.sh home
iwctl
```

Connect the Wi-Fi from `iwctl`.

## Package management

Packages are split into packs. `core` is always active; the rest are optional.

| Pack | Purpose |
|---|---|
| `core` | WM, shell, terminal, editor, base CLI, fonts |
| `daily` | browser, multimedia, office, productivity |
| `dev` | languages, compilers, databases, dev tools |
| `games` | Steam and GOG client |
| `hacking` | categories only, no packages yet |

Enable or disable packs in `packs.nix`:

```nix
{
  my.enabledPacks = [
    "daily"
    "dev"
    "games"
    # "hacking"
  ];
}
```

Then apply:

```bash
nix run .#home-manager -- switch --flake .#demian@arch -b backup
```

Where things live:

| What | Where |
|---|---|
| A user package | `home/packs/<pack>/` |
| Always-on packages | `home/packs/core/packages.nix` |
| Active packs | `packs.nix` |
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
etc/            -> /etc (only files declared in system/*.nix)

bootstrap/      installation, checks, network, /etc restore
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

# Apply /etc changes
sudo nix run .#system-manager -- switch --flake .#arch --sudo

# Home Manager rollback
home-manager generations
home-manager switch --rollback

# Nix cleanup
home-manager expire-generations '-14 days'
nix-collect-garbage -d
```

system-manager has no rollback. Backups live under `/var/backups/nix-*` and can be restored with:

```bash
sudo ./bootstrap/restore-etc.sh --list
sudo ./bootstrap/restore-etc.sh /var/backups/nix-...
```

Switch network modes with:

```bash
./bootstrap/net-mode.sh status
sudo ./bootstrap/net-mode.sh home
sudo ./bootstrap/net-mode.sh university
```

## Notes

- Hyprland, Kitty, zsh, Steam, CUPS, HPLIP, and reflector stay in pacman.
- Vim is the core fallback; Neovim comes from `dev` and its wrapper provides `tree-sitter`, `git`, `curl`, and `ripgrep` for `vim.pack` and plugins.
- `EDITOR`/`VISUAL` point to `nvim` when `dev` is enabled, otherwise to `vim`.
- Luciole needs GVfs for trash and remote folders: `sudo pacman -S gvfs`.
- CUPS is installed but the service is off: `sudo systemctl enable --now cups`.
- Brave uses the FileChooser portal: `.config/xdg-desktop-portal/hyprland-portals.conf` selects Luciole, and Luciole's upstream `FileManager1` service is linked as `org.freedesktop.FileManager1.service` for "Show in folder". After editing the portal config, run `systemctl --user restart xdg-desktop-portal.service`.
- The dark system theme is set with Home Manager's `gtk` and `qt` modules (`home/modules/theme.nix`); Hyprland propagates `QT_QPA_PLATFORMTHEME` from `.config/hypr/config/enviroment.lua`, so run `hyprctl reload` after changing it.
- `/boot` and systemd-boot are managed manually.
- `nixpkgs` follows `nixos-unstable`; updating can bring large changes.
- Secrets are not stored in this repo.
