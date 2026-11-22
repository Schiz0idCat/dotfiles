# Packs de paquetes — documento de trabajo

Documento para revisar la taxonomía y anotar cambios, dudas y pedidos antes de escribir el `flake.nix`.

**Leyenda de origen**

- `D` = ya estaba en los dotfiles originales
- `P` = instalado como paquete explícito de pacman
- `A` = instalado desde AUR (foreign)
- `G` = instalado fuera de pacman (por ejemplo, `go install`)
- `N` = todavía no está en el repo; candidato a agregar
- `S` = capa de sistema; no va en packs de usuario

> `hacking` queda **solo con categorías**, sin paquetes declarados por ahora.

---

## Resumen de packs

| Pack | Estado actual | ¿Conmutable? | Alcance |
|---|---|---|---|
| `core` | siempre activo | no | WM, shell, terminal, editor, CLI base, fuentes |
| `daily` | activo | sí | navegador, multimedia, oficina, productividad |
| `dev` | activo | sí | lenguajes, compiladores, DB, herramientas |
| `games` | activo | sí | Steam y cliente de GOG |
| `hacking` | apagado | sí | solo categorías por ahora |
| `system` | capa aparte | no | `/etc`, boot, servicios, drivers, login |

> Estado en `packs.nix`: `daily`, `dev` y `games` activos; `hacking` apagado.

---

## `core` — siempre activo

### WM / escritorio

| Paquete | Origen | Notas |
|---|---|---|
| `hyprland` | D/P | compositor; el binario sigue en pacman |
| `hypridle` | D/P | |
| `hyprlock` | D/P | |
| `hyprpaper` | D/P | |
| `hyprsunset` | D/P | |
| `hyprshot` | D/P | en Nix, con `grim`/`slurp`/`wl-clipboard` |
| `xdg-desktop-portal-hyprland` | D/P | portal; también puede ir en `system` |
| `waybar` | D/P | |
| `wofi` | D/P | |
| `swaync` | D/P | |
| `wl-clipboard` | D/P | |
| `capitaine-cursors` | D/P | |

> `appmenu-gtk-module` se retira: era solo un módulo de menú global GTK, sin uso en Hyprland/Waybar.

### Terminal / shell

| Paquete | Origen | Notas |
|---|---|---|
| `kitty` | D/P | |
| `zsh` | D/P | |
| `oh-my-zsh` | D | en Nix va por `programs.zsh.oh-my-zsh` |
| `zsh-autosuggestions` | D/P | |
| `zsh-syntax-highlighting` | D/P | |
| `fzf-tab` | D/P | en Nix: `zsh-fzf-tab` |
| `oh-my-posh` | D/A | |

### Editor

| Paquete | Origen | Notas |
|---|---|---|
| `neovim` | D/P | config y plugins independientes (`vim.pack`) |
| `vim` | P | alta confirmada; fallback de Neovim |

### CLI base

| Paquete | Origen | Notas |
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
| `imagemagick` | P | lo usa `panels.sh` |
| `playerctl` | P | lo usa `player.sh` |

> `openssh` pasa a `dev.tools`. `pavucontrol` pasa a `daily`.

### Fuentes

| Paquete | Origen | Notas |
|---|---|---|
| `fontconfig` | D/P | en Nix va por `fonts.fontconfig` |
| `ttf-jetbrains-mono-nerd` | D/P | |
| `ttf-arimo-nerd` | D/A | en Nix: `nerd-fonts.arimo` |
| `ttf-opensans` | D/P | |
| `noto-fonts` | D/P | |
| `noto-fonts-cjk` | D/P | |
| `noto-fonts-emoji` | D/P | |
| `noto-fonts-extra` | D/P | |

---

## `daily` — uso diario / trabajo

### Archivos

| Paquete | Origen | Notas |
|---|---|---|
| `dolphin` | D/P | movido desde `core` |

### Navegadores

| Paquete | Origen | Notas |
|---|---|---|
| `brave-bin` | D/A | en Nix: `brave` |
| `firefox` | P | |

### Multimedia

| Paquete | Origen | Notas |
|---|---|---|
| `spotify-launcher` | D/P | en Nix: `spotify` (unfree) |
| `mpv` | D/P | sin `yt-dlp`; si se necesita reproducir URLs, se reinstala |
> Se retiran `yt-dlp` y `ani-cli`.

### Oficina

| Paquete | Origen | Notas |
|---|---|---|
| `libreoffice-fresh` | D/P | en Nix: `libreoffice` |

### Productividad

| Paquete | Origen | Notas |
|---|---|---|
| `obsidian` | P | |
| `zotero` | A | queda en AUR: nixpkgs arrastra un Firefox ESR inseguro |
| `anki` | P | |
| `obs-studio` | P | movido desde `Creativo` |

### Social / remoto

| Paquete | Origen | Notas |
|---|---|---|
| `discord` | D/P | unfree |
| `zoom` | A | queda en AUR: el paquete de nixpkgs está roto |

> Se retira `rustdesk`.

### Otros

| Paquete | Origen | Notas |
|---|---|---|
| `qbittorrent` | P | |
| `pavucontrol` | P | control de audio; tenés `~/.config/pavucontrol.ini` |

> Se retira `translate-shell`. La categoría `Creativo` desaparece: `shotcut` se retira y `obs-studio` pasa a Productividad.

---

## `dev` — programación

### `dev/language-tools/c-cpp`

| Paquete | Origen | Notas |
|---|---|---|
| `gcc` | P | compilador GNU |
| `clang-tools` | P | clangd, clang-format, clang-tidy; el compilador `clang` queda del sistema para evitar choque de `c++` |
| `llvm` | P | infraestructura de Clang; normalmente dependencia |
| `cmake` | P | sistema de build |

### `dev/language-tools/python`

| Paquete | Origen | Notas |
|---|---|---|
| `python` | P | |
| `uv` | P | reemplaza `pip` y `pipx` para la mayoría de los casos |
| `python-pip` | P | opcional; solo si se usa `pip` fuera de `uv` |
| `python-pipx` | P | opcional; `uv tool` cubre lo mismo |

> Se retira `python-termcolor`.

### `dev/language-tools/go`

| Paquete | Origen | Notas |
|---|---|---|
| `go` | D/P | |

### `dev/language-tools/rust`

| Paquete | Origen | Notas |
|---|---|---|
| `rust` | N | paquete Arch que provee `rustc` + `cargo`; en Nix se declaran `rustc` y `cargo`. Reemplaza a `rustup`. |

### `dev/language-tools/node`

| Paquete | Origen | Notas |
|---|---|---|
| `nodejs` | P | incluye `npm`; no declarar `npm` aparte |

### `dev/language-tools/java`

| Paquete | Origen | Notas |
|---|---|---|
| `jdk25-openjdk` | P | la config de Neovim apunta a Java 24/11; corregir en Neovim |

### `dev/language-tools/latex`

Mínimo recomendado:

| Paquete | Origen | Notas |
|---|---|---|
| `texlive-basic` | P | base |
| `texlive-latex` | P | LaTeX |
| `texlive-latexrecommended` | P | paquetes recomendados |
| `texlive-bin` | P | binarios |
| `texlive-langspanish` | P | español |
| `biber` | P | solo si se usa `biblatex` |

Opcionales según uso:

| Paquete | Origen | Notas |
|---|---|---|
| `texlive-mathscience` | P | matemática/ciencia |
| `texlive-pictures` | P | TikZ/dibujos |
| `texlive-latexextra` | P | colección extra grande |
| `texlive-fontsrecommended` | P | fuentes |
| `texlive-binextra` | P | binarios extra |
| `texlive-bibtexextra` | P | estilos bibliográficos |
| `texlive-plaingeneric` | P | paquetes genéricos |

> TeX Live es modular en Arch. Hoy ocupa ~700 MB; con el mínimo se baja a ~125 MB.
>
> En el módulo Nix actual se instala `texliveSmall.withPackages` con `collection-langspanish` y `biber`.

### `dev/language-tools/cross`

| Paquete | Origen | Notas |
|---|---|---|
| `mingw-w64-gcc` | P | compilación cruzada para Windows |

### `dev/databases`

No se declara PostgreSQL. Se maneja por proyecto, sin Nix. Si algún proyecto necesita el cliente, se instala aparte.

### `dev/tools`

| Paquete | Origen | Notas |
|---|---|---|
| `git` | P | |
| `git-filter-repo` | P | reescribir historia de Git |
| `lazygit` | D/P | |
| `github-cli` | D/P | |
| `dbeaver-bin` | P | en Nix: `dbeaver-bin` |
| `code` | — | eliminado de pacman; en Nix se usa `vscode` |
| `opencode` | P | |
| `openssh` | P | cliente SSH; movido desde `core` |

### `dev/containers`

| Paquete | Origen | Notas |
|---|---|---|
| `docker` | P | motor + CLI; el daemon se resuelve aparte |
| `docker-buildx` | P | plugin de BuildKit |
| `docker-compose` | P | plugin de Compose v2 |

> El daemon de Docker **no** va en `system`. Opciones: Docker rootless como servicio de usuario, o levantar `dockerd` a mano cuando se use. Si no se usa, se pueden omitir los tres.

---

## `games` — Steam y GOG

> Principio: el pack contiene **herramientas**, no juegos individuales.

| Paquete | Origen | Notas |
|---|---|---|
| `steam` | P | queda en pacman/Flatpak; Nix en Arch da problemas por 32 bits/FHS/drivers |
| `minigalaxy` | N | cliente nativo de GOG para Linux |

---

## `hacking` — solo categorías (sin paquetes por ahora)

> No declarar paquetes hasta saber cuáles se usan.

### Reconocimiento / OSINT

- [ ] Definir herramientas
- [ ] Definir si van al pack o a un devShell

### Web

- [ ] Definir herramientas

### Redes e infraestructura

- [ ] Definir herramientas
- [ ] Tener en cuenta capabilities/root

### Wireless

- [ ] Definir herramientas
- [ ] Suele necesitar modo monitor y permisos especiales

### Credenciales

- [ ] Definir herramientas

### Explotación

- [ ] Definir herramientas

### Post-explotación / Active Directory

- [ ] Definir herramientas

### Reversing / forense

- [ ] Definir herramientas

### Utilidades

- [ ] Wordlists, proxies, herramientas de apoyo

### Notas para cuando se declaren

- En nixpkgs, el cracker es `thc-hydra`; `hydra` es el sistema de CI.
- `wireshark`, `tcpdump`, `nmap`, `arp-scan` necesitan capabilities; en Nix no se crean wrappers automáticamente.
- **Capabilities**: permisos especiales a nivel de kernel para hacer cosas privilegiadas sin ser root (por ejemplo, capturar tráfico de red). Si alguna herramienta las necesita, se resuelve fuera del pack: se deja en pacman o se crea un wrapper con system-manager. Por ahora no se declara nada.
- Algunas herramientas son unfree o dependen de Java.
- Las que ya están instaladas se listan en el inventario de revisión, no como parte del pack.

---

## `system` — capa aparte (no es pack)

### Base

| Paquete | ¿Viene con Arch? | Notas |
|---|---|---|
| `base` | Sí | meta paquete base |
| `systemd` / `pacman` | Sí | parte de `base` |
| `linux` | No en `base`; lo instala el instalador | kernel |
| `linux-firmware` | No en `base`; lo instala el instalador | firmware |
| `intel-ucode` | Lo instala el instalador en Intel | recomendado |
| `btrfs-progs` | No | necesario porque usás btrfs |
| `efibootmgr` | No | necesario para EFI |
| `exfatprogs` | No | opcional; solo si usás exFAT |
| `base-devel` | **No** | necesario para `makepkg`/AUR/yay |
| `linux-headers` | **No** | opcional; solo para compilar módulos/DKMS |
| `nix` | No | instalado aparte |

### Boot / login

| Paquete | Origen | Notas |
|---|---|---|
| `systemd-boot` | S | bootloader actual; parte de systemd; `/boot` se gestiona a mano |
| `greetd` + `greetd-tuigreet` | P/S | login elegido |

> Se retiran `sddm` y el tema SDDM. `greetd` reemplaza el login; el tema SDDM ya no aplica.
>
> El repo tenía un tema GRUB, pero el sistema arranca con **systemd-boot** y `/boot/grub/grub.cfg` no existe. El tema GRUB se eliminó.

### Wayland / Qt

| Paquete | Origen | Notas |
|---|---|---|
| `qt5-wayland` | P/S | runtime para apps Qt en Wayland |
| `qt6-wayland` | P/S | runtime para apps Qt en Wayland |

> `qt6-base`, `qt6-svg` y `qt6-multimedia-ffmpeg` no se declaran explícitamente: vienen como dependencias de apps o del tema SDDM retirado.

### Red

| Paquete | Origen | Notas |
|---|---|---|
| `iwd` | P/S | Wi-Fi principal |
| `networkmanager` | P/S | solo para la red de la universidad; configurar con backend iwd |
| `iptables` | P/S | **se queda**: es dependencia de `iproute2`, que es parte de `base` |

> El cliente SSH está en `dev.tools`; el servidor SSH no se declara.
>
> `iwd` es el Wi-Fi principal. NetworkManager queda instalado y apagado; cuando se use para la universidad, usa iwd como backend. `systemd-networkd` sigue activo para la configuración IP: si NetworkManager se pelea por la interfaz, hay que parar networkd mientras se use.
>
> No correr `iwd` y NetworkManager peleando por la misma interfaz. Configurar NetworkManager con `wifi.backend=iwd` y usarlo solo cuando haga falta.
>
> Se retira `tailscale` (estaba enabled pero stopped).

### Audio

| Paquete | ¿Obligatorio? | Notas |
|---|---|---|
| `pipewire` | **Sí** | núcleo; lo requieren portales, Qt6, WirePlumber, etc. |
| `wireplumber` | **Sí** | session manager; configs versionadas en `.config/wireplumber/` |
| `pipewire-pulse` | **Sí** | compatibilidad PulseAudio; lo usan Firefox, mpv, OBS, Zoom, etc. |
| `libpulse` | **Sí** | librería cliente; la requieren muchísimas apps |
| `pipewire-jack` | **Sí, por dependencias** | lo requieren `mpv`, `obs-studio`, `waybar`, `ffmpeg`, `portaudio` |
| `pipewire-alsa` | Recomendado | compatibilidad con apps ALSA; barato |
| `pavucontrol` | Recomendado | en `daily`; tenés configuración propia |


> Las configs de WirePlumber (`50-alsa-acp.conf`, `51-disable-acp-hda.lua`) están versionadas en `.config/wireplumber/` y se instalan con Home Manager.

### Bluetooth

| Paquete | ¿Necesario? | Notas |
|---|---|---|
| `bluez` | **Sí** | daemon/stack; servicio activo |
| `bluez-utils` | **Sí** | provee `bluetoothctl`, usado por `.local/bin/bluetooth.sh` |


### Contenedores

No van en `system`: `docker`, `docker-buildx` y `docker-compose` están en `dev/containers`.

### Impresión

| Paquete | Origen | Notas |
|---|---|---|
| `cups` | P/S | sistema de impresión; se queda. El servicio debe estar habilitado: `sudo systemctl enable --now cups` |
| `hplip` | P/S | drivers HP; se queda |

### Energía / filesystem

| Paquete | Origen | Notas |
|---|---|---|
| `zram-generator` | P/S | **se queda**: crea swap comprimida en RAM; hoy `zram0` de 3.7 GB activo |
| `reflector` | P/S | **se queda**: actualiza la lista de servidores de pacman |

> `reflector` actualiza la lista de servidores desde donde `pacman` descarga paquetes. El `.timer` es la tarea programada que lo ejecuta.

### Dependencias que no conviene declarar

| Paquete | Origen | Notas |
|---|---|---|
| `webkit2gtk-4.1` | P | dependencia de apps |
| `yay` | A/S | bootstrap de AUR; no lo necesita Nix |

---

## Paquetes retirados / no declarar

| Paquete | Motivo |
|---|---|
| `yt-dlp` | pedido; mpv pierde reproducción de URLs, se reinstala si hace falta |
| `ani-cli` | pedido |
| `rustdesk` | pedido |
| `shotcut` | pedido |
| `translate-shell` | pedido |
| `python-termcolor` | pedido; dependencia innecesaria |
| `eclipse-clp` | pedido |
| `coin-or-mp` | pedido |
| `postgresql` | pedido; se maneja por proyecto, sin Nix |
| `rustup` | reemplazado por `rustc` + `cargo` |
| `ttf-ms-fonts` | pedido; se elimina |
| `tailscale` | pedido; estaba enabled pero stopped |
| `sddm` + tema | reemplazado por `greetd` |
| `grub` + tema | no se usa: el bootloader actual es systemd-boot |
| `plasma-desktop` | sin fallback de escritorio |
| `blueman` | GUI no usada |
| `bluez-obex` | OBEX no usado |
| `appmenu-gtk-module` | menú global GTK no usado |
| `alsa-utils` | opcional; no hay configs |
| `gst-plugin-pipewire` | dependencia de rustdesk |
| `sof-firmware` | a probar sin él; se reinstala si falla audio/mic |
| `lutris`, `heroic`, `prismlauncher`, `mangohud`, `gamemode`, `retroarch`, `dolphin-emu`, `rpcs3`, `cemu`, `bottles` | candidatos de games descartados |
| `daggerfall-unity-bin` | juego individual; fuera del pack |
| `minecraft-launcher` | fuera del pack; GOG/Steam son los elegidos |
| `qt6-base`, `qt6-svg`, `qt6-multimedia-ffmpeg` | no se declaran; vienen como dependencias de apps/tema retirado |

---

## Inventario de revisión

### Importantes que faltaban en los dotfiles originales

- [x] `python`, `uv`
- [x] `gcc`, `clang-tools`, `llvm`, `cmake`
- [x] `nodejs` (npm)
- [x] `jdk25-openjdk`
- [x] `docker`, `docker-buildx`, `docker-compose`
- [x] `imagemagick`
- [x] `openssh`
- [x] `git`, `git-filter-repo`
- [x] `biber` y TeX Live
- [x] `mingw-w64-gcc`, `rlwrap`
- [x] `dbeaver-bin`, `code`, `opencode`

### Herramientas de hacking ya instaladas (referencia, no declaración)

`nmap`, `masscan`, `sqlmap`, `whatweb`, `wpscan`, `hydra`, `tcpdump`, `wireshark-qt`, `exploitdb`, `netexec`, `smbmap`, `joomscan`, `caido-desktop`, `arp-scan`, `sshpass`, `sslscan`, `openbsd-netcat`, `inetutils`, `iptables`, y `ffuf` instalado con `go install` en `~/.local/share/go/bin`.

### Huérfanos / debug

Hay 62 paquetes huérfanos y varios `-debug` (`gcc15`, `electron39`, `qt5-*`, etc.).

**Decisión:** no se limpian. Hay un formateo previsto y el riesgo de romper dependencias de AUR no compensa el espacio recuperado.

Si en el futuro se quiere limpiar, revisar primero:

```bash
pacman -Qtdq
pacman -Qtdq | grep -- '-debug$'
```

No limpiar a ciegas: algunos pueden ser dependencias no declaradas de paquetes AUR.

---

## Glosario / dudas resueltas

- **`appmenu-gtk-module`**: módulo GTK para menús globales (DBusMenu). No se usa en Hyprland/Waybar. Retirado.
- **`translate-shell`**: CLI de Google Translate (`trans`). Retirado.
- **`git-filter-repo`**: reescribe historia de Git (reemplazo de `filter-branch`); útil para borrar secretos/archivos grandes. Se queda en `dev.tools`.
- **`base-devel`**: herramientas de compilación de Arch (`gcc`, `make`, `pkgconf`, etc.) necesarias para `makepkg`/AUR. **No viene por defecto**. En Nix no existe como paquete; cada derivación trae sus herramientas. Queda en `system`.
- **`gcc` vs `clang`**: ambos compilan C/C++. En este setup se instala `gcc` de Nix y `clang-tools` (clangd, clang-format, clang-tidy); el compilador `clang` queda en `/usr/bin/clang` para evitar el choque de `bin/c++`.
- **`llvm`**: infraestructura de compiladores y librerías; `clang` depende de ella. Normalmente no hace falta declararla aparte.
- **`python-pip` vs `python-pipx`**: `pip` instala en el entorno actual; `pipx` instala apps CLI en entornos aislados. `uv` puede reemplazar a ambos (`uv pip`, `uv tool`).
- **`biber`**: procesador de bibliografía para `biblatex`; necesario solo si usás `biblatex`.
- **LaTeX**: Arch lo divide en colecciones. No hace falta tener todo; ver la sección `dev/language-tools/latex`.
- **Docker (3 paquetes)**: `docker` = motor + CLI; `docker-buildx` = builds multi-arquitectura; `docker-compose` = Compose v2. Solo `docker` es imprescindible; los otros son extras.
- **`sof-firmware`**: firmware para el DSP de audio de Intel (Sound Open Firmware). Algunos portátiles lo necesitan; en tu caso el audio usa el driver clásico. Se retira y se prueba.
- **`reflector`**: actualiza la lista de servidores (mirrors) de pacman. Se queda.
- **`zram-generator`**: crea swap comprimida en RAM. En 8 GB es útil; se queda.
- **`hplip`**: drivers/herramientas de impresoras HP. Se queda.
- **Capabilities**: permisos especiales a nivel de kernel que permiten a un binario hacer cosas privilegiadas sin ser root (por ejemplo, capturar tráfico de red). Las necesitan herramientas como `nmap`, `tcpdump`, `wireshark` o `arp-scan`. En Nix no se configuran solas: si se usan, se dejan en pacman o se crean wrappers con system-manager.
- **Java**: la config de Neovim (`JAVA_HOME` y `jdtls`) apunta a `java-24`/`java-11`, pero el sistema tiene `jdk25-openjdk`. Hay que corregir la config de Neovim; no es un tema de Nix.

---

## Notas de mapeo a Nix

| Actual | Nix / Home Manager |
|---|---|
| `brave-bin` | `brave` |
| `spotify-launcher` | `spotify` (unfree) |
| `fzf-tab-source` | `zsh-fzf-tab` |
| `ttf-arimo-nerd` | `nerd-fonts.arimo` |
| `npm` | `nodejs` (incluye npm) |
| `oh-my-zsh` (curl) | `programs.zsh.oh-my-zsh` |
| `zsh-autosuggestions` / `zsh-syntax-highlighting` | `programs.zsh.plugins` |
| `fontconfig` | `fonts.fontconfig` |
| `capitaine-cursors` | `home.pointerCursor` |
| `hyprland` (config) | `xdg.configFile` (el binario sigue en pacman) |
| `systemd-boot` | manual; `/boot` no se gestiona desde Nix |
| `greetd` | system-manager |
| `yay` | no hace falta con Nix |
| `hydra` (cracker) | `thc-hydra` |

---

## Decisiones pendientes

### Aplicadas

- [x] Rust: `rustc` + `cargo`; `rustup` retirado.
- [x] PostgreSQL: no se instala; se maneja por proyecto, sin Nix.
- [x] `ttf-ms-fonts`: eliminado.
- [x] `sof-firmware`: se retira y se prueba; si falla audio/mic, se reinstala.
- [x] Micrófono sin `sof-firmware`: probado; captura audio (media -40.8 dB, pico -29 dB).
- [x] `daily`: activo por diseño.
- [x] `hplip`: se queda.
- [x] Huérfanos de pacman: no se limpian; hay formateo previsto.
- [x] Capabilities de `hacking`: explicadas en el glosario; por ahora no se declaran y, si se usan, se resuelven fuera del pack (pacman o wrappers de system-manager).

### Pendientes

- [ ] Probar salida de audio (parlantes/auriculares).
- [ ] Configurar impresora y probar impresión (CUPS está instalado pero el servicio está apagado).
- [ ] Probar el cambio `net-mode.sh university` en vivo.
- [ ] Reiniciar y confirmar que greetd abre Hyprland.
- [ ] Definir herramientas de `hacking` (solo cuando se usen).

---

## Peticiones / cambios

> Escribí acá las modificaciones, altas, bajas o dudas. Después las aplico al `flake.nix`.

### Altas

- [ ]

### Bajas

- [ ]

### Cambios de categoría

- [ ]

### Dudas

- [ ]

### Otros pedidos

- [ ]

---

## Historial de cambios aplicados

- `dolphin` movido de `core` a `daily`.
- `vim` agregado a `core`.
- `openssh` movido a `dev.tools`.
- `pavucontrol` movido a `daily`.
- `obs-studio` movido a Productividad.
- `yt-dlp`, `ani-cli`, `rustdesk`, `shotcut`, `translate-shell` retirados.
- `python-termcolor`, `eclipse-clp`, `coin-or-mp` retirados.
- `postgresql` retirado; se maneja por proyecto, sin Nix.
- `rustup` reemplazado por `rustc` + `cargo`.
- `ttf-ms-fonts` retirado.
- `tailscale` retirado.
- `sddm` y tema SDDM retirados; login con `greetd` + `tuigreet`.
- Detectado que el bootloader real es systemd-boot; el tema GRUB no se usa y queda en el repo.
- `plasma-desktop` retirado.
- `docker`, `docker-buildx`, `docker-compose` movidos a `dev/containers`.
- `hplip` y `cups` se conservan para impresión.
- `blueman` y `bluez-obex` retirados; Bluetooth mínimo `bluez` + `bluez-utils`.
- `appmenu-gtk-module` retirado.
- `reflector` conservado; `zram-generator` conservado.
- Audio reducido a `pipewire`, `wireplumber`, `pipewire-pulse`, `libpulse`, `pipewire-jack`, `pipewire-alsa`; `alsa-utils`, `gst-plugin-pipewire` y `sof-firmware` retirados/pendientes de prueba.
- `games` reducido a `steam` y `minigalaxy`.
- `dev` reorganizado en `language-tools/<lenguaje>`.
- LaTeX reducido a un mínimo recomendado, con colecciones opcionales.
- `networkmanager` + `iwd`: iwd principal; NetworkManager con backend iwd para la universidad.
- `iptables` conservado por dependencia de `iproute2`.
- Configs de WirePlumber movidas a `.config/wireplumber/` y gestionadas por Home Manager.
- Java de Neovim actualizado a `/usr/lib/jvm/default` (java-25).
- `bootstrap/pacman-base.txt` reducido a delta; bootstrap con `chsh`, `--now` y `system-manager build` previo.
- `mpv/input.conf` vacío eliminado.
- Scripts de Hyprland enlazados desde el repo a `~/.local/bin`; `work_flow` solo con `dev`.
- Archivos de texto unificados en `.config/`, `.local/` y `etc/`, con symlinks directos al repo.
- Agregado `bootstrap/restore-etc.sh` para restaurar backups de `/etc`.
- LaTeX con `collection-langspanish` mediante `texliveSmall.withPackages`.
- `bootstrap/pacman-base.txt` incluye `cups`, `hplip` y `reflector`, y `bootstrap/arch.sh` filtra comentarios/líneas vacías.
- `bootstrap/arch.sh` ya no deshabilita `reflector.timer`; habilita CUPS y reflector.
- `bootstrap/net-mode.sh` permite `status` sin root y persiste el modo elegido.
- `bootstrap/arch.sh` y `p0-system.sh` ya no sugieren SDDM como fallback (no está instalado).
- Configuraciones `20-ethernet/wlan/wwan.network` versionadas en `etc/systemd/network/` y gestionadas por system-manager.
- Agregada `INSTALL.md` con la guía de reinstalación y prueba en VM.
- `gcc` + `clang-tools` para evitar el choque de `bin/c++`; `clang` queda del sistema.
