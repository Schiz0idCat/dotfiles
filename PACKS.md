# Package packs

Reference document for the taxonomy: which package goes in each pack, where it comes from, and why. To apply a change, edit `packs.nix` or the pack module and record the change in [`CHANGELOG.md`](CHANGELOG.md).

**Origin legend**

- `D` = already present in the original dotfiles
- `P` = installed as an explicit pacman package
- `A` = installed from AUR (foreign)
- `G` = installed outside pacman (for example, `go install`)
- `N` = new relative to the original dotfiles; it may already be declared in a pack
- `S` = system layer; it does not go in user packs

> `hacking` has **categories only**, with no packages declared yet.

---

## Pack summary

| Pack | Current state | Toggleable? | Scope |
|---|---|---|---|
| `core` | always active | no | WM, shell, terminal, editor, base CLI, fonts |
| `daily` | active | yes | browser, multimedia, office, productivity |
| `dev` | active | yes | languages, compilers, databases, tools |
| `games` | active | yes | Steam and GOG client |
| `hacking` | off | yes | categories only for now |
| `system` | separate layer | no | `/etc`, boot, services, drivers, login |

> State in `packs.nix`: `daily`, `dev`, and `games` active; `hacking` off.

---

## `core` — always active

### WM / desktop

| Package | Origin | Notes |
|---|---|---|
| `hyprland` | D/P | compositor; the binary stays in pacman |
| `hypridle` | D/P | |
| `hyprlock` | D/P | |
| `hyprpaper` | D/P | |
| `hyprsunset` | D/P | |
| `hyprshot` | D/P | Nix version, with `grim`/`slurp`/`wl-clipboard` |
| `xdg-desktop-portal-hyprland` | D/P | portal; could also go in `system` |
| `waybar` | D/P | |
| `wofi` | D/P | |
| `swaync` | D/P | |
| `wl-clipboard` | D/P | |
| `capitaine-cursors` | D/P | |

> `appmenu-gtk-module` is removed: it was only a GTK global-menu module, unused in Hyprland/Waybar.

### Terminal / shell

| Package | Origin | Notes |
|---|---|---|
| `kitty` | D/P | |
| `zsh` | D/P | |
| `oh-my-zsh` | D | in Nix it goes through `programs.zsh.oh-my-zsh` |
| `zsh-autosuggestions` | D/P | |
| `zsh-syntax-highlighting` | D/P | |
| `fzf-tab` | D/P | in Nix: `zsh-fzf-tab` |
| `oh-my-posh` | D/A | |

### Editor

| Package | Origin | Notes |
|---|---|---|
| `neovim` | D/P | config and plugins are independent (`vim.pack`) |
| `vim` | P | confirmed addition; Neovim fallback |

### Base CLI

| Package | Origin | Notes |
|---|---|---|
| `curl` | D/N | |
| `wget` | D/P | |
| `fd` | D/P | |
| `bat` | D/P | |
| `lsd` | D/P | |
| `fzf` | D/P | |
| `zoxide` | D/P | |
| `btop` | D/P | |
| `ncdu` | D/P | |
| `brightnessctl` | D/P | |
| `7zip` | P | |
| `imagemagick` | P | used by `panels.sh` |
| `playerctl` | P | used by `player.sh` |

> `openssh` moves to `dev.tools`. `pavucontrol` moves to `daily`.

### Fonts

| Package | Origin | Notes |
|---|---|---|
| `fontconfig` | D/P | in Nix it goes through `fonts.fontconfig` |
| `ttf-jetbrains-mono-nerd` | D/P | |
| `ttf-arimo-nerd` | D/A | in Nix: `nerd-fonts.arimo` |
| `ttf-opensans` | D/P | |
| `noto-fonts` | D/P | |
| `noto-fonts-cjk` | D/P | |
| `noto-fonts-emoji` | D/P | |
| `noto-fonts-extra` | D/P | |

---

## `daily` — daily use / work

### Files

| Package | Origin | Notes |
|---|---|---|
| `dolphin` | D/P | moved from `core` |

### Browsers

| Package | Origin | Notes |
|---|---|---|
| `brave-bin` | D/A | in Nix: `brave` |
| `firefox` | P | |

### Multimedia

| Package | Origin | Notes |
|---|---|---|
| `spotify-launcher` | D/P | in Nix: `spotify` (unfree) |
| `mpv` | D/P | without `yt-dlp`; reinstall it if URL playback is needed |
> `yt-dlp` and `ani-cli` are removed.

### Office

| Package | Origin | Notes |
|---|---|---|
| `libreoffice-fresh` | D/P | in Nix: `libreoffice` |

### Productivity

| Package | Origin | Notes |
|---|---|---|
| `obsidian` | P | |
| `zotero` | A | stays in AUR: nixpkgs pulls in an insecure Firefox ESR |
| `anki` | P | |
| `obs-studio` | P | moved from `Creative` |

### Social / remote

| Package | Origin | Notes |
|---|---|---|
| `discord` | D/P | unfree |
| `zoom` | A | stays in AUR: the nixpkgs package is broken |

> `rustdesk` is removed.

### Other

| Package | Origin | Notes |
|---|---|---|
| `qbittorrent` | P | |
| `pavucontrol` | P | audio control; you have `~/.config/pavucontrol.ini` |

> `translate-shell` is removed. The `Creative` category disappears: `shotcut` is removed and `obs-studio` moves to Productivity.

---

## `dev` — programming

### `dev/language-tools/c-cpp`

| Package | Origin | Notes |
|---|---|---|
| `gcc` | P | GNU compiler |
| `clang-tools` | P | clangd, clang-format, clang-tidy; the `clang` compiler stays on the system to avoid the `c++` conflict |
| `llvm` | P | Clang infrastructure; usually a dependency |
| `cmake` | P | build system |

### `dev/language-tools/python`

| Package | Origin | Notes |
|---|---|---|
| `python` | P | |
| `uv` | P | replaces `pip` and `pipx` for most cases |
| `python-pip` | P | optional; only if `pip` is used outside `uv` |
| `python-pipx` | P | optional; `uv tool` covers the same use case |

> `python-termcolor` is removed.

### `dev/language-tools/go`

| Package | Origin | Notes |
|---|---|---|
| `go` | D/P | |

### `dev/language-tools/rust`

| Package | Origin | Notes |
|---|---|---|
| `rust` | N | Arch package that provides `rustc` + `cargo`; in Nix, `rustc` and `cargo` are declared. Replaces `rustup`. |

### `dev/language-tools/node`

| Package | Origin | Notes |
|---|---|---|
| `nodejs` | P | includes `npm`; do not declare `npm` separately |

### `dev/language-tools/java`

| Package | Origin | Notes |
|---|---|---|
| `jdk25-openjdk` | P | Neovim config points to Java 24/11; fix it in Neovim |

### `dev/language-tools/latex`

Recommended minimum:

| Package | Origin | Notes |
|---|---|---|
| `texlive-basic` | P | base |
| `texlive-latex` | P | LaTeX |
| `texlive-latexrecommended` | P | recommended packages |
| `texlive-bin` | P | binaries |
| `texlive-langspanish` | P | Spanish |
| `biber` | P | only if `biblatex` is used |

Optional depending on use:

| Package | Origin | Notes |
|---|---|---|
| `texlive-mathscience` | P | math/science |
| `texlive-pictures` | P | TikZ/drawings |
| `texlive-latexextra` | P | very large collection |
| `texlive-fontsrecommended` | P | fonts |
| `texlive-binextra` | P | extra binaries |
| `texlive-bibtexextra` | P | bibliography styles |
| `texlive-plaingeneric` | P | generic packages |

> TeX Live is modular on Arch. It currently takes ~700 MB; the minimum brings it down to ~125 MB.
>
> The current Nix module installs `texliveSmall.withPackages` with `collection-langspanish` and `biber`.

### `dev/language-tools/cross`

| Package | Origin | Notes |
|---|---|---|
| `mingw-w64-gcc` | P | cross-compilation for Windows |

### `dev/databases`

PostgreSQL is not declared. It is handled per project, without Nix. If a project needs the client, install it separately.

### `dev/tools`

| Package | Origin | Notes |
|---|---|---|
| `git` | P | |
| `git-filter-repo` | P | rewrite Git history |
| `lazygit` | D/P | |
| `github-cli` | D/P | |
| `dbeaver-bin` | P | in Nix: `dbeaver-bin` |
| `code` | — | removed from pacman; in Nix, use `vscode` |
| `opencode` | P | |
| `openssh` | P | SSH client; moved from `core` |

### `dev/containers`

| Package | Origin | Notes |
|---|---|---|
| `docker` | P | engine + CLI; the daemon is handled separately |
| `docker-buildx` | P | BuildKit plugin |
| `docker-compose` | P | Compose v2 plugin |

> The Docker daemon does **not** go in `system`. Options: rootless Docker as a user service, or start `dockerd` manually when needed. If unused, all three can be omitted.

---

## `games` — Steam and GOG

> Principle: the pack contains **tools**, not individual games.

| Package | Origin | Notes |
|---|---|---|
| `steam` | P | stays in pacman/Flatpak; Nix on Arch has 32-bit/FHS/driver issues |
| `minigalaxy` | N | native GOG client for Linux |

---

## `hacking` — categories only (no packages yet)

> Do not declare packages until it is clear which ones are used.

### Recon / OSINT

- [ ] Define tools
- [ ] Decide whether they go in the pack or a devShell

### Web

- [ ] Define tools

### Networks and infrastructure

- [ ] Define tools
- [ ] Keep capabilities/root in mind

### Wireless

- [ ] Define tools
- [ ] Usually needs monitor mode and special permissions

### Credentials

- [ ] Define tools

### Exploitation

- [ ] Define tools

### Post-exploitation / Active Directory

- [ ] Define tools

### Reversing / forensics

- [ ] Define tools

### Utilities

- [ ] Wordlists, proxies, supporting tools

### Notes for when they are declared

- In nixpkgs, the cracker is `thc-hydra`; `hydra` is the CI system.
- `wireshark`, `tcpdump`, `nmap`, and `arp-scan` need capabilities; Nix does not create wrappers automatically.
- **Capabilities**: special kernel-level permissions that let a binary do privileged things without being root (for example, capturing network traffic). If a tool needs them, it is handled outside the pack: keep it in pacman or create a wrapper with system-manager. Nothing is declared for now.
- Some tools are unfree or depend on Java.
- Tools that are already installed are listed in the review inventory, not as part of the pack.

---

## `system` — separate layer (not a pack)

### Base

| Package | Comes with Arch? | Notes |
|---|---|---|
| `base` | Yes | base meta package |
| `systemd` / `pacman` | Yes | part of `base` |
| `linux` | Not in `base`; the installer adds it | kernel |
| `linux-firmware` | Not in `base`; the installer adds it | firmware |
| `intel-ucode` | The installer adds it on Intel | recommended |
| `btrfs-progs` | No | required because you use btrfs |
| `efibootmgr` | No | required for EFI |
| `exfatprogs` | No | optional; only if you use exFAT |
| `base-devel` | **No** | required for `makepkg`/AUR/yay |
| `linux-headers` | **No** | optional; only for building modules/DKMS |
| `nix` | No | installed separately |

### Boot / login

| Package | Origin | Notes |
|---|---|---|
| `systemd-boot` | S | current bootloader; part of systemd; `/boot` is managed by hand |
| `greetd` + `greetd-tuigreet` | P/S | chosen login |

> `sddm` and the SDDM theme are removed. `greetd` replaces the login; the SDDM theme no longer applies.
>
> The repo had a GRUB theme, but the system boots with **systemd-boot** and `/boot/grub/grub.cfg` does not exist. The GRUB theme was removed.

### Wayland / Qt

| Package | Origin | Notes |
|---|---|---|
| `qt5-wayland` | P/S | runtime for Qt apps on Wayland |
| `qt6-wayland` | P/S | runtime for Qt apps on Wayland |

> `qt6-base`, `qt6-svg`, and `qt6-multimedia-ffmpeg` are not declared explicitly: they come as dependencies of apps or the removed SDDM theme.

### Network

| Package | Origin | Notes |
|---|---|---|
| `iwd` | P/S | main Wi-Fi backend |
| `networkmanager` | P/S | only for the university network; configure with the iwd backend |
| `iptables` | P/S | **stays**: it is a dependency of `iproute2`, which is part of `base` |

> The SSH client is in `dev.tools`; the SSH server is not declared.
>
> `iwd` is the main Wi-Fi backend. In home mode, `systemd-networkd` provides IP configuration. In university mode, NetworkManager uses iwd as the backend. To switch persistently, use `bootstrap/net-mode.sh`; do not run both services by hand.
>
> The `20-ethernet/wlan/wwan.network` configs are versioned in `etc/systemd/network/` and managed by system-manager.
>
> `tailscale` is removed (it was enabled but stopped).

### Audio

| Package | Required? | Notes |
|---|---|---|
| `pipewire` | **Yes** | core; required by portals, Qt6, WirePlumber, etc. |
| `wireplumber` | **Yes** | session manager; configs versioned in `.config/wireplumber/` |
| `pipewire-pulse` | **Yes** | PulseAudio compatibility; used by Firefox, mpv, OBS, Zoom, etc. |
| `libpulse` | **Yes** | client library; required by a large number of apps |
| `pipewire-jack` | **Yes, for dependencies** | required by `mpv`, `obs-studio`, `waybar`, `ffmpeg`, `portaudio` |
| `pipewire-alsa` | Recommended | ALSA app compatibility; cheap |
| `pavucontrol` | Recommended | in `daily`; you have a custom config |


> The WirePlumber configs (`50-alsa-acp.conf`, `51-disable-acp-hda.lua`) are versioned in `.config/wireplumber/` and installed by Home Manager.

### Bluetooth

| Package | Needed? | Notes |
|---|---|---|
| `bluez` | **Yes** | daemon/stack; service active |
| `bluez-utils` | **Yes** | provides `bluetoothctl`, used by `.local/bin/bluetooth.sh` |


### Containers

They do not go in `system`: `docker`, `docker-buildx`, and `docker-compose` are in `dev/containers`.

### Printing

| Package | Origin | Notes |
|---|---|---|
| `cups` | P/S | printing system; stays. The service must be enabled: `sudo systemctl enable --now cups` |
| `hplip` | P/S | HP drivers; stays |

### Power / filesystem

| Package | Origin | Notes |
|---|---|---|
| `zram-generator` | P/S | **stays**: creates compressed swap in RAM; currently `zram0` is 3.7 GB and active |
| `reflector` | P/S | **stays**: updates pacman's server list |

> `reflector` updates the list of servers pacman downloads packages from. The `.timer` is the scheduled task that runs it.

### Dependencies that should not be declared

| Package | Origin | Notes |
|---|---|---|
| `webkit2gtk-4.1` | P | app dependency |
| `yay` | A/S | AUR helper; only used for Zotero/Zoom, not declared by Nix |

---

## Removed / do-not-declare packages

| Package | Reason |
|---|---|
| `yt-dlp` | requested; mpv loses URL playback, reinstall if needed |
| `ani-cli` | requested |
| `rustdesk` | requested |
| `shotcut` | requested |
| `translate-shell` | requested |
| `python-termcolor` | requested; unnecessary dependency |
| `eclipse-clp` | requested |
| `coin-or-mp` | requested |
| `postgresql` | requested; handled per project, without Nix |
| `rustup` | replaced by `rustc` + `cargo` |
| `ttf-ms-fonts` | requested; removed |
| `tailscale` | requested; was enabled but stopped |
| `sddm` + theme | replaced by `greetd` |
| `grub` + theme | unused: the current bootloader is systemd-boot |
| `plasma-desktop` | no desktop fallback |
| `blueman` | GUI not used |
| `bluez-obex` | OBEX not used |
| `appmenu-gtk-module` | GTK global menu not used |
| `alsa-utils` | optional; no configs |
| `gst-plugin-pipewire` | rustdesk dependency |
| `sof-firmware` | removed; microphone tested; audio output still to test |
| `lutris`, `heroic`, `prismlauncher`, `mangohud`, `gamemode`, `retroarch`, `dolphin-emu`, `rpcs3`, `cemu`, `bottles` | discarded game candidates |
| `daggerfall-unity-bin` | individual game; outside the pack |
| `minecraft-launcher` | outside the pack; GOG/Steam are the chosen ones |
| `qt6-base`, `qt6-svg`, `qt6-multimedia-ffmpeg` | not declared; they come as dependencies of apps/the removed theme |

---

## Review inventory

### Important items missing from the original dotfiles

- [x] `python`, `uv`
- [x] `gcc`, `clang-tools`, `llvm`, `cmake`
- [x] `nodejs` (npm)
- [x] `jdk25-openjdk`
- [x] `docker`, `docker-buildx`, `docker-compose`
- [x] `imagemagick`
- [x] `openssh`
- [x] `git`, `git-filter-repo`
- [x] `biber` and TeX Live
- [x] `mingw-w64-gcc`, `rlwrap`
- [x] `dbeaver-bin`, `vscode` (`code` command), `opencode`

### Hacking tools already installed (reference, not declared)

Reference list; it may have changed. Check with `pacman -Q <package>` before assuming it is still installed.

`nmap`, `masscan`, `sqlmap`, `whatweb`, `wpscan`, `hydra`, `tcpdump`, `wireshark-qt`, `exploitdb`, `netexec`, `smbmap`, `joomscan`, `caido-desktop`, `arp-scan`, `sshpass`, `sslscan`, `openbsd-netcat`, `inetutils`, `iptables`, and `ffuf` installed with `go install` in `~/.local/share/go/bin`.

### Orphans / debug

There are 62 orphaned packages and several `-debug` packages (`gcc15`, `electron39`, `qt5-*`, etc.).

**Decision:** they are not cleaned up. A format is planned and the risk of breaking AUR dependencies is not worth the recovered space.

If you want to clean them up in the future, check first:

```bash
pacman -Qtdq
pacman -Qtdq | grep -- '-debug$'
```

Do not clean blindly: some may be undeclared dependencies of AUR packages.

---

## Glossary / resolved questions

- **`appmenu-gtk-module`**: GTK module for global menus (DBusMenu). Not used in Hyprland/Waybar. Removed.
- **`translate-shell`**: Google Translate CLI (`trans`). Removed.
- **`git-filter-repo`**: rewrites Git history (replacement for `filter-branch`); useful for removing secrets/large files. Stays in `dev.tools`.
- **`base-devel`**: Arch build tools (`gcc`, `make`, `pkgconf`, etc.) needed for `makepkg`/AUR. **Not installed by default**. It does not exist as a Nix package; each derivation brings its own tools. Stays in `system`.
- **`gcc` vs `clang`**: both compile C/C++. This setup installs Nix `gcc` and `clang-tools` (clangd, clang-format, clang-tidy); the `clang` compiler stays at `/usr/bin/clang` to avoid the `bin/c++` conflict.
- **`llvm`**: compiler and library infrastructure; `clang` depends on it. Usually it does not need to be declared separately.
- **`python-pip` vs `python-pipx`**: `pip` installs into the current environment; `pipx` installs CLI apps in isolated environments. `uv` can replace both (`uv pip`, `uv tool`).
- **`biber`**: bibliography processor for `biblatex`; only needed if you use `biblatex`.
- **LaTeX**: Arch splits it into collections. You do not need everything; see the `dev/language-tools/latex` section.
- **Docker (3 packages)**: `docker` = engine + CLI; `docker-buildx` = multi-architecture builds; `docker-compose` = Compose v2. Only `docker` is essential; the others are extras.
- **`sof-firmware`**: firmware for the Intel audio DSP (Sound Open Firmware). Some laptops need it; on this machine audio uses the classic driver. It was removed and the microphone works; audio output still needs testing.
- **`reflector`**: updates pacman's server (mirror) list. Stays.
- **`zram-generator`**: creates compressed swap in RAM. Useful on 8 GB; stays.
- **`hplip`**: HP printer drivers/tools. Stays.
- **Capabilities**: special kernel-level permissions that let a binary do privileged things without being root (for example, capturing network traffic). Tools such as `nmap`, `tcpdump`, `wireshark`, or `arp-scan` need them. Nix does not configure them automatically: if used, keep them in pacman or create wrappers with system-manager.
- **Java**: the Neovim config (`JAVA_HOME` and `jdtls`) points to `java-24`/`java-11`, but the system has `jdk25-openjdk`. Fix the Neovim config; this is not a Nix issue.

---

## Nix mapping notes

| Current | Nix / Home Manager |
|---|---|
| `brave-bin` | `brave` |
| `spotify-launcher` | `spotify` (unfree) |
| `fzf-tab-source` | `zsh-fzf-tab` |
| `ttf-arimo-nerd` | `nerd-fonts.arimo` |
| `npm` | `nodejs` (includes npm) |
| `oh-my-zsh` (curl) | `programs.zsh.oh-my-zsh` |
| `zsh-autosuggestions` / `zsh-syntax-highlighting` | `programs.zsh.plugins` |
| `fontconfig` | `fonts.fontconfig` |
| `capitaine-cursors` | `home.pointerCursor` |
| `hyprland` (config) | `xdg.configFile` (the binary stays in pacman) |
| `systemd-boot` | manual; `/boot` is not managed by Nix |
| `greetd` | system-manager |
| `yay` | does not go in packs; only used for AUR (Zotero, Zoom) |
| `hydra` (cracker) | `thc-hydra` |

---

## Decisions and pending items

### Applied

- [x] Rust: `rustc` + `cargo`; `rustup` removed.
- [x] PostgreSQL: not installed; handled per project, without Nix.
- [x] `ttf-ms-fonts`: removed.
- [x] `sof-firmware`: removed; microphone tested (mean -40.8 dB, peak -29 dB). Audio output still to test.
- [x] `daily`: active by design.
- [x] `hplip`: stays.
- [x] Pacman orphans: not cleaned up; a format is planned.
- [x] `hacking` capabilities: explained in the glossary; not declared for now, and if used they are handled outside the pack (pacman or system-manager wrappers).

### Pending

- [ ] Test audio output (speakers/headphones).
- [ ] Configure the printer and test printing (CUPS is installed but the service is off).
- [ ] Test `net-mode.sh university` live.
- [ ] Reboot and confirm greetd opens Hyprland.
- [ ] Define `hacking` tools (only when they are used).

---

## How to record a change

1. Edit `packs.nix` or the matching pack module.
2. Update the table in this document if the taxonomy changes.
3. Record the change in [`CHANGELOG.md`](CHANGELOG.md).

For large additions, removals, or questions, note them in a branch first instead of leaving draft sections here.

---

## History

The applied-change history is in [`CHANGELOG.md`](CHANGELOG.md).
