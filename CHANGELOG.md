# Changelog

Cambios relevantes del repo. El detalle línea por línea está en `git log`.

## 2026-11-22 — P4: documentación

- Agregado `ARCHITECTURE.md` con decisiones, capas, modelo de symlinks, packs y guía de extensión.
- Agregado `TROUBLESHOOTING.md` con diagnóstico de login, red, audio, CUPS, Home Manager y system-manager.
- Agregado este `CHANGELOG.md` y movido el historial que estaba en `PACKS.md`.
- `README.md` con mapa completo del repo, tabla de “dónde editar cada cosa” e índice de documentación.
- `PACKS.md` sin la sección vacía de peticiones; actualizadas las notas de red, `vscode` y `sof-firmware`.
- `INSTALL.md` con el modo de red aclarado y `hp-setup` con sudo.
- `bootstrap/check.sh` verifica que existan los documentos principales.

## 2026-11-22 — P3: validación y consistencia

- `bootstrap/pacman-base.txt` incluye `cups`, `hplip` y `reflector`.
- `bootstrap/arch.sh` filtra comentarios y líneas vacías, habilita CUPS y reflector y ya no deshabilita `reflector.timer`.
- `bootstrap/arch.sh` y `bootstrap/p0-system.sh` ya no sugieren SDDM como fallback.
- `bootstrap/net-mode.sh` permite `status` sin root y persiste el modo elegido.
- Configuraciones `20-ethernet/wlan/wwan.network` versionadas en `etc/systemd/network/` y gestionadas por system-manager.
- Agregada `INSTALL.md`.
- Validado: greetd activo, micrófono, GPU Intel/Mesa, Bluetooth y red iwd + systemd-networkd.
- Pendiente: CUPS apagado, salida de audio, cambio a modo universidad, reinicio real y prueba en VM.

## 2026-11-22 — P2: consolidación

- Ruta del repo centralizada en `my.dotfilesDir`.
- Agregado `bootstrap/check.sh`.
- Home Manager y system-manager fijados al `flake.lock` como paquetes del flake.
- Agregado `bootstrap/net-mode.sh`.
- Documentación sincronizada con el estado real.
- Limpieza de generaciones y store de Nix (4.9 GiB liberados).

## 2026-11-22 — P1: limpieza de Arch

- Retirados: `sddm`, `plasma-desktop`, `tailscale`, `postgresql`, `rustup`, `blueman`, `bluez-obex`, `appmenu-gtk-module`, `ttf-ms-fonts`, `whisper.cpp-cuda-bin`, `yt-dlp`, `ani-cli`, `rustdesk`, `shotcut`, `translate-shell`, `python-termcolor`, `eclipse-clp`, `coin-or-mp` y `code` de pacman.
- VS Code de Microsoft instalado desde Nix como `vscode`.
- Login con greetd; SDDM eliminado.
- Conservados `cups`, `hplip`, `reflector`, `steam`, `dolphin`, `zotero` y `zoom`.
- Huérfanos de pacman no limpiados por decisión: hay formateo previsto.

## Migración inicial

- `dolphin` movido de `core` a `daily`.
- `vim` agregado a `core`.
- `openssh` movido a `dev.tools`.
- `pavucontrol` movido a `daily`.
- `obs-studio` movido a Productividad.
- `docker`, `docker-buildx` y `docker-compose` movidos a `dev/containers`.
- `games` reducido a `steam` (pacman) y `minigalaxy` (Nix).
- `dev` reorganizado en `language-tools/<lenguaje>`.
- LaTeX reducido a `texliveSmall.withPackages` con `collection-langspanish` y `biber`.
- `gcc` + `clang-tools` para evitar el choque de `bin/c++`; `clang` queda del sistema.
- Audio reducido a `pipewire`, `wireplumber`, `pipewire-pulse`, `libpulse`, `pipewire-jack` y `pipewire-alsa`.
- `sof-firmware` retirado; micrófono probado sin él.
- Configs de WirePlumber movidas a `.config/wireplumber/` y gestionadas por Home Manager.
- Java de Neovim actualizado a `/usr/lib/jvm/default` (java-25).
- `bootstrap/pacman-base.txt` reducido a delta; bootstrap con `chsh`, `--now` y `system-manager build` previo.
- `mpv/input.conf` vacío eliminado.
- Scripts de Hyprland enlazados desde el repo a `~/.local/bin`; `work_flow` solo con `dev`.
- Archivos de texto unificados en `.config/`, `.local/` y `etc/`, con symlinks directos al repo.
- Agregado `bootstrap/restore-etc.sh`.
- Detectado que el bootloader real es systemd-boot; el tema GRUB no se usa.
- `iptables` conservado por dependencia de `iproute2`.
