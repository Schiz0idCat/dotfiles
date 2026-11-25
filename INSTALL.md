# Fresh installation

Guide to rebuild this setup on a new Arch Linux install. It is intended for a **test VM** or a clean installation, not for the current system.

## Requirements

- Arch Linux `x86_64`.
- **systemd-boot** bootloader. The repo does not manage GRUB or `/boot`.
- User `demian` with sudo. The repo uses `/home/demian/dotfiles` by default.
- Internet connection throughout the process.
- Disk space: **30 GB or more**. Nix, TeX Live, and the `dev` apps take a fair amount.
- `git` installed to clone the repo.

If the user is not `demian` or the repo lives elsewhere, adjust:

- `home/demian.nix` (`home.username`, `home.homeDirectory`).
- `my.dotfilesDir` in `home/modules/dotfile.nix`.
- `USER_NAME` in `bootstrap/arch.sh`.

## 1. Install the base with archinstall

From the Arch ISO:

```bash
archinstall
```

Recommended configuration:

| Option | Value |
|---|---|
| Profile | `minimal` or `server`, **no desktop** |
| Bootloader | `systemd-boot` |
| Audio | `pipewire` |
| Network | NetworkManager or iwd; leave the connection working |
| User | `demian`, with sudo |
| Additional packages | `git` |

You do not need to install Hyprland or Nix by hand: the bootstrap installs them. The dotfiles are cloned in step 2.

Reboot and log in as `demian`.

## 2. Clone the repo

```bash
sudo pacman -S --needed git
git clone -b nix-migration https://github.com/schiz0idcat/dotfiles.git /home/demian/dotfiles
cd /home/demian/dotfiles
```

The `nix-migration` branch contains the migration. Once it is merged, cloning `main` is enough.

## 3. Run the bootstrap

```bash
sudo ./bootstrap/arch.sh
```

The script:

1. installs the packages from `bootstrap/pacman-base.txt`;
2. changes the shell to zsh;
3. enables iwd, Bluetooth, Nix, CUPS, reflector, and greetd;
4. enables flakes in `/etc/nix/nix.conf`;
5. validates `system-manager` before touching `/etc`;
6. backs up the `/etc` files it will replace;
7. applies Home Manager and system-manager;
8. configures greetd and the GPU setup;
9. verifies greetd, `start-hyprland`, and NetworkManager/iwd.

It does not force the network mode and does not reboot on its own. If `archinstall` left NetworkManager active, run this after the bootstrap:

```bash
sudo ./bootstrap/net-mode.sh home
iwctl
```

and connect the Wi-Fi from `iwctl`.

## 4. Reboot and verify

```bash
sudo reboot
```

Checklist:

- [ ] greetd shows the `tuigreet` login.
- [ ] Hyprland starts with the repo config.
- [ ] Waybar, Kitty, Wofi, and SwayNC work.
- [ ] `./bootstrap/check.sh` ends with `Checks OK`.
- [ ] `./bootstrap/net-mode.sh status` shows the expected mode; in home mode, iwd + systemd-networkd are active.
- [ ] `/etc/systemd/network/20-wlan.network` exists and Wi-Fi gets an IP over DHCP.
- [ ] `code --version` shows VS Code from Nix.
- [ ] `work_flow` exists and opens.
- [ ] `pdflatex`, `biber`, `gcc`, `clangd`, `rustc`, and `cargo` work.
- [ ] Audio and the microphone work without `sof-firmware`.
- [ ] `nix shell nixpkgs#mesa-demos -c glxinfo -B` shows the GPU renderer.

## 5. Manual steps after the bootstrap

### Printer

CUPS is installed and enabled by the bootstrap. If it is not active:

```bash
sudo systemctl enable --now cups
```

The printer is configured separately:

```bash
sudo hp-setup -i          # if it is an HP printer
# or open http://localhost:631
```

### Steam

Steam stays in pacman because Nix on Arch has problems with 32-bit, FHS, and drivers. It requires `multilib`.

Edit `/etc/pacman.conf`, uncomment the `[multilib]` and `Include` lines, then:

```bash
sudo pacman -Syu steam
```

`minigalaxy` comes from the `games` pack in Nix.

### Zotero and Zoom

They stay in AUR. Install a helper if you do not have one:

```bash
sudo pacman -S --needed base-devel
git clone https://aur.archlinux.org/yay.git /tmp/yay
cd /tmp/yay && makepkg -si
yay -S zotero zoom
```

### Docker

The client is in `dev`, but the daemon is not. Two options:

- rootless with `dockerd-rootless-setuptool.sh`;
- manual: `sudo systemctl start docker`.

## 6. VM test

The most important test is rebuilding everything in a VM before trusting the bootstrap.

1. Create a VM with **8 GB RAM** and **40 GB disk**.
2. Install Arch with `archinstall` following section 1.
3. Take a snapshot before the bootstrap.
4. Clone the repo and run `sudo ./bootstrap/arch.sh`.
5. Go through the checklist in section 4.
6. Optional: test `bootstrap/restore-etc.sh` inside the VM. It has not been run on the real machine.

If something fails, restore the snapshot and fix the script before testing again.

## 7. Recovery

Extended guide: [`TROUBLESHOOTING.md`](TROUBLESHOOTING.md).

If greetd does not start, log in through a TTY with `Ctrl+Alt+F2`:

```bash
sudo systemctl status greetd
journalctl -u greetd -n 50
Hyprland          # starts the session manually
```

If `/etc` is broken:

```bash
sudo ./bootstrap/restore-etc.sh --list
sudo ./bootstrap/restore-etc.sh /var/backups/nix-arch-...
```

If Home Manager is broken:

```bash
home-manager generations
home-manager switch --rollback
```

If there is no network:

```bash
./bootstrap/net-mode.sh status
sudo ./bootstrap/net-mode.sh home
# or
sudo ./bootstrap/net-mode.sh university
```

## Known limitations

- `/etc` goes through the Nix store; editing `etc/` requires `system-manager switch`.
- system-manager has no rollback of its own; backups are the safety net.
- `/boot` and systemd-boot are manual.
- Orphaned pacman packages are not cleaned up; a format is planned.
- The repo assumes user `demian` and path `/home/demian/dotfiles`.
