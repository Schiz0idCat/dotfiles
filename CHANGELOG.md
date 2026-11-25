# Changelog

Relevant repo changes. Line-by-line detail is in `git log`.

## 2026-11-25 — English translation

- Translated the documentation, script messages, and code comments to English.
- No functional changes.

## 2026-11-22 — P4: documentation

- Added `ARCHITECTURE.md` with decisions, layers, symlink model, packs, and the extension guide.
- Added `TROUBLESHOOTING.md` with diagnostics for login, network, audio, CUPS, Home Manager, and system-manager.
- Added this `CHANGELOG.md` and moved the history that was in `PACKS.md`.
- `README.md` with the full repo map, a “where to edit what” table, and a documentation index.
- `PACKS.md` without the empty requests section; updated network, `vscode`, and `sof-firmware` notes.
- `INSTALL.md` with the network mode clarified and `hp-setup` using sudo.
- `bootstrap/check.sh` checks that the main documents exist.

## 2026-11-22 — P3: validation and consistency

- `bootstrap/pacman-base.txt` includes `cups`, `hplip`, and `reflector`.
- `bootstrap/arch.sh` filters comments and blank lines, enables CUPS and reflector, and no longer disables `reflector.timer`.
- `bootstrap/arch.sh` and `bootstrap/p0-system.sh` no longer suggest SDDM as a fallback.
- `bootstrap/net-mode.sh` allows `status` without root and persists the chosen mode.
- `20-ethernet/wlan/wwan.network` configs versioned in `etc/systemd/network/` and managed by system-manager.
- Added `INSTALL.md`.
- Validated: greetd active, microphone, Intel/Mesa GPU, Bluetooth, and iwd + systemd-networkd.
- Pending: CUPS off, audio output, university mode switch, real reboot, and VM test.

## 2026-11-22 — P2: consolidation

- Repo path centralized in `my.dotfilesDir`.
- Added `bootstrap/check.sh`.
- Home Manager and system-manager pinned to `flake.lock` as flake packages.
- Added `bootstrap/net-mode.sh`.
- Documentation synchronized with the real state.
- Cleaned up generations and the Nix store (4.9 GiB freed).

## 2026-11-22 — P1: Arch cleanup

- Removed: `sddm`, `plasma-desktop`, `tailscale`, `postgresql`, `rustup`, `blueman`, `bluez-obex`, `appmenu-gtk-module`, `ttf-ms-fonts`, `whisper.cpp-cuda-bin`, `yt-dlp`, `ani-cli`, `rustdesk`, `shotcut`, `translate-shell`, `python-termcolor`, `eclipse-clp`, `coin-or-mp`, and pacman `code`.
- Microsoft VS Code installed from Nix as `vscode`.
- Login with greetd; SDDM removed.
- Kept `cups`, `hplip`, `reflector`, `steam`, `dolphin`, `zotero`, and `zoom`.
- Pacman orphans not cleaned up by decision: a format is planned.

## Initial migration

- `dolphin` moved from `core` to `daily`.
- `vim` added to `core`.
- `openssh` moved to `dev.tools`.
- `pavucontrol` moved to `daily`.
- `obs-studio` moved to Productivity.
- `docker`, `docker-buildx`, and `docker-compose` moved to `dev/containers`.
- `games` reduced to `steam` (pacman) and `minigalaxy` (Nix).
- `dev` reorganized into `language-tools/<language>`.
- LaTeX reduced to `texliveSmall.withPackages` with `collection-langspanish` and `biber`.
- `gcc` + `clang-tools` to avoid the `bin/c++` conflict; `clang` stays on the system.
- Audio reduced to `pipewire`, `wireplumber`, `pipewire-pulse`, `libpulse`, `pipewire-jack`, and `pipewire-alsa`.
- `sof-firmware` removed; microphone tested without it.
- WirePlumber configs moved to `.config/wireplumber/` and managed by Home Manager.
- Neovim Java updated to `/usr/lib/jvm/default` (java-25).
- `bootstrap/pacman-base.txt` reduced to a delta; bootstrap with `chsh`, `--now`, and a prior `system-manager build`.
- Empty `mpv/input.conf` removed.
- Hyprland scripts linked from the repo to `~/.local/bin`; `work_flow` only with `dev`.
- Text files unified under `.config/`, `.local/`, and `etc/`, with direct symlinks to the repo.
- Added `bootstrap/restore-etc.sh`.
- Detected that the real bootloader is systemd-boot; the GRUB theme is unused.
- `iptables` kept as a dependency of `iproute2`.
