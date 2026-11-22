# Dotfiles + Nix (Arch Linux)

Este repo pasó de un instalador bash a una configuración declarativa con **Nix**:

- **Home Manager standalone** para el userland, dotfiles y packs.
- **system-manager** para archivos de `/etc` y unidades systemd.
- **Arch Linux + pacman** para el sistema base (kernel, drivers, bootloader, servicios).
- **Neovim queda independiente**: su paquete y plugins no se gestionan con Nix.

## Documentación

- [`INSTALL.md`](INSTALL.md): instalación desde cero y prueba en VM.
- [`ARCHITECTURE.md`](ARCHITECTURE.md): decisiones, capas, symlinks, packs y cómo extender el repo.
- [`PACKS.md`](PACKS.md): taxonomía de paquetes y decisiones.
- [`TROUBLESHOOTING.md`](TROUBLESHOOTING.md): diagnóstico y recuperación.
- [`CHANGELOG.md`](CHANGELOG.md): historial de cambios relevantes.

## Estructura

El repo refleja `$HOME` para lo que se enlaza y contiene el código que aplica esa configuración:

```text
.config/        -> ~/.config
.local/bin/     -> ~/.local/bin (archivo por archivo)
.local/share/   -> ~/.local/share
etc/            -> /etc (solo archivos declarados en system/*.nix)

bootstrap/      instalación, checks, red y restauración de /etc
home/           módulos de Home Manager y packs
lib/packs.nix   lista de packs válidos
system/         módulos de system-manager
packs.nix       packs activos
flake.nix       entradas, Home Manager y system-manager
flake.lock      versiones fijadas de las entradas
```

Las configuraciones y scripts se enlazan al repo con `mkOutOfStoreSymlink`, así que editarlos no requiere `home-manager switch`.

Excepciones:

- `~/.config/zsh`: Home Manager genera `.zshrc` y `.zshenv`; se enlazan solo `init.zsh` y `aliases.zsh`.
- `~/.config/fontconfig`: Home Manager genera `fonts.conf`; se enlaza solo `conf.d/50-user.conf`.
- `/etc`: system-manager no tiene un equivalente a `mkOutOfStoreSymlink`; `etc/` es la fuente, pero aplicar cambios requiere `system-manager switch`. **No todo `/etc` está gestionado**: solo los archivos declarados en `system/*.nix`. El resto sigue siendo de Arch o se configura a mano.

### Dónde editar cada cosa

| Quiero cambiar… | Voy a… |
|---|---|
| Un paquete de usuario | `home/packs/<pack>/` |
| Qué packs están activos | `packs.nix` |
| Un dotfile | `.config/...` |
| Un script | `.local/bin/...` |
| Un archivo de `/etc` | `etc/...` + `system/*.nix` |
| Un servicio o el login | `system/*.nix` |
| El bootstrap o la red | `bootstrap/` |
| La lista de packs válidos | `lib/packs.nix` |

## Estado actual

- Rama de trabajo: **`nix-migration`**. `main` queda intacto hasta el merge.
- Bootloader: **systemd-boot** (no GRUB). El tema GRUB viejo fue eliminado.
- Login: **greetd + tuigreet** activo; SDDM eliminado.
- Red: **iwd** como Wi-Fi principal. En este sistema `systemd-networkd` está activo y `NetworkManager` apagado; para la universidad, `net-mode.sh university` usa NetworkManager con backend iwd. Las configuraciones `20-ethernet/wlan/wwan.network` están versionadas en `etc/systemd/network/` y las gestiona system-manager. Para alternar, usar `bootstrap/net-mode.sh`; no levantar los dos servicios a mano.
- Packs actuales: `core` siempre, `daily` + `dev` + `games` activos; `hacking` apagado.
- Docker: solo cliente/plugins en `dev`; el daemon se resuelve aparte (rootless o manual con `dockerd`).
- Audio: las configs de WirePlumber ahora están versionadas en `.config/wireplumber/`.

## Comandos

```bash
# Home Manager (fijado al flake.lock)
nix run .#home-manager -- switch --flake .#demian@arch -b backup

# system-manager: validar sin tocar /etc
nix run .#system-manager -- build --flake .#arch

# system-manager
sudo nix run .#system-manager -- switch --flake .#arch --sudo

# Checks previos
./bootstrap/check.sh

# Rollback de Home Manager
home-manager generations
home-manager switch --rollback

# system-manager todavía no tiene rollback: hacer backup de /etc antes de un switch.
# Para desactivar lo aplicado: sudo nix run .#system-manager -- deactivate

# Limpieza
home-manager expire-generations '-14 days'
nix-collect-garbage -d

# Formato
nix fmt
```

Antes de evaluar el flake, los archivos nuevos tienen que estar trackeados por git:

```bash
git add .config .local etc flake.nix flake.lock packs.nix lib home system bootstrap ./*.md
```

## P0: aplicar system-manager y cambiar el login

Esta sección es para un **sistema Arch ya existente** con Home Manager activo. En una instalación nueva, usar `bootstrap/arch.sh` (ver [`INSTALL.md`](INSTALL.md)).

Con Home Manager ya activo, el resto de P0 se hace con:

```bash
sudo ./bootstrap/p0-system.sh
```

El script valida `system-manager build`, respalda/remueve los `/etc` que va a tomar, aplica el switch, verifica greetd/NetworkManager y deshabilita SDDM. No reinicia solo.

Si algo sale mal, los backups están en `/var/backups/nix-*` y se pueden restaurar con:

```bash
sudo ./bootstrap/restore-etc.sh --list
sudo ./bootstrap/restore-etc.sh /var/backups/nix-p0-...
```

## Red: cambiar entre casa y universidad

```bash
./bootstrap/net-mode.sh status          # no requiere root
sudo ./bootstrap/net-mode.sh home
sudo ./bootstrap/net-mode.sh university
```

`home` usa iwd + systemd-networkd. `university` usa NetworkManager con iwd como backend. El cambio es persistente: ajusta qué servicios quedan habilitados.

## Activar/desactivar packs

Editar `packs.nix`:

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

Y volver a ejecutar `home-manager switch`.

## Bootstrap en una Arch nueva

`bootstrap/arch.sh` instala la lista delta de `bootstrap/pacman-base.txt` con `pacman -S --needed` (sin hacer un upgrade completo), cambia el shell a zsh, habilita `nix-daemon`, iwd, Bluetooth, CUPS, reflector y greetd, activa flakes, valida `system-manager build`, hace backup de los archivos de `/etc` que system-manager va a tomar y recién ahí aplica Home Manager + system-manager.

No fuerza el modo de red: deja iwd habilitado y respeta lo que haya configurado `archinstall`. Para pasar a iwd + systemd-networkd, ejecutar `sudo ./bootstrap/net-mode.sh home` después del bootstrap (ver [`INSTALL.md`](INSTALL.md)).

**Revisarlo antes de ejecutarlo**, especialmente la parte que mueve archivos de `/etc`. No está pensado para correrlo en el sistema actual.

`bootstrap/arch.sh` y `bootstrap/p0-system.sh` comparten `bootstrap/lib.sh`: backup de `/etc`, validación/aplicación de system-manager, cambio de login y setup de GPU. También dejan `experimental-features` en `/etc/nix/nix.conf`.

La guía completa de reinstalación, incluida la prueba en una VM, está en [`INSTALL.md`](INSTALL.md).

## Validación

Última revisión: **2026-11-22**.

| Área | Resultado |
|---|---|
| greetd | Activo y habilitado; `config.toml` apunta a `start-hyprland` |
| Audio | PipeWire, PipeWire-Pulse y WirePlumber activos; fuente y sink presentes |
| Micrófono | Probado sin `sof-firmware`: captura audio (media -40.8 dB, pico -29 dB) |
| GPU | `non-nixos-gpu` aplicado; OpenGL Intel Mesa 26.3.1 (ADL GT2) |
| Bluetooth | Controlador encendido |
| Red | iwd + systemd-networkd activos; NetworkManager apagado |
| VS Code | `1.147.0` desde Nix |
| `work_flow` | Presente (pack `dev` activo) |
| CUPS | Instalado pero **apagado**; falta habilitarlo y configurar impresora |
| Red versionada | `etc/systemd/network/20-*.network` en el repo; falta aplicar `system-manager switch` |
| Reinicio | Pendiente de probar greetd en un arranque real |
| Reinstalación en VM | Pendiente; guía y checklist en `INSTALL.md` |

## Mantenimiento

```bash
# Actualizar dependencias y validar antes de aplicar
nix flake update
./bootstrap/check.sh
nix run .#home-manager -- switch --flake .#demian@arch -b backup

# Ver y volver a una generación anterior
home-manager generations
home-manager switch --rollback

# Limpieza
home-manager expire-generations '-14 days'
nix-collect-garbage -d
```

system-manager no tiene rollback. Antes de un cambio de `/etc`, hacer backup con `bootstrap/restore-etc.sh --list` como referencia y conservar los backups en `/var/backups/nix-*`.

Notas de actualización:

- `nixpkgs` apunta a `nixos-unstable`. Actualizar puede traer cambios grandes; hacerlo con el repo limpio y commitear `flake.lock` por separado.
- `home.stateVersion` **no es la versión de los paquetes**. Se deja en el valor con el que se creó la configuración (`26.05`) y solo se cambia siguiendo las notas de Home Manager.
- Los paquetes no libres se permiten por nombre en `home/demian.nix` (`allowUnfreePredicate`). Para agregar uno, ver [`ARCHITECTURE.md`](ARCHITECTURE.md).

## Notas

- Hyprland, portal, Waybar, Wofi, SwayNC, Kitty, zsh, Neovim y Steam siguen en pacman por acoplamiento al sistema. Nix gestiona su configuración.
- Dolphin, Zotero y Zoom también quedan en pacman/AUR: Dolphin por KDE/KIO, Zotero por el Firefox ESR inseguro de nixpkgs y Zoom porque el paquete está roto. Para AUR hace falta `yay` u otro helper.
- Steam queda fuera del bootstrap porque requiere `multilib`; se instala a mano después de habilitarlo.
- `cups`, `hplip` y `reflector` se conservan: CUPS para imprimir, HPLIP para la impresora HP, y reflector para mantener actualizada la lista de servidores de pacman.
- CUPS está instalado pero el servicio está apagado. Para imprimir: `sudo systemctl enable --now cups` y configurar la impresora.
- Los 62 paquetes huérfanos de pacman **no se limpian**: hay un formateo previsto y algunos pueden ser dependencias de AUR.
- `code` de pacman fue eliminado; VS Code de Microsoft se instala con el pack `dev` como `vscode`.
- system-manager solo toca `/etc` y systemd. `/boot` y systemd-boot quedan manuales.
- Los scripts de Hyprland se enlazan directamente desde `.local/bin/` al repo; `work_flow` solo se enlaza si `dev` está activo.
- Las configs de WirePlumber se instalan desde `.config/wireplumber/`.
- Home Manager en Arch avisa que falta el setup de GPU para paquetes Nix. En este sistema ya está aplicado (`/run/opengl-driver` existe y `glxinfo` usa Mesa Intel); si se reinstala, `bootstrap/lib.sh` lo ejecuta.
- `PACKS.md` es la fuente de verdad de la taxonomía de paquetes.
- `bootstrap/check.sh` valida sintaxis de scripts, whitespace de git, presencia de la documentación, flake, Home Manager y system-manager antes de un switch.
- Para agregar un pack, un módulo o un paquete no libre, ver [`ARCHITECTURE.md`](ARCHITECTURE.md).
- Para diagnosticar fallas de login, red, audio o CUPS, ver [`TROUBLESHOOTING.md`](TROUBLESHOOTING.md).
