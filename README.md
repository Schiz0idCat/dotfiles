# Dotfiles + Nix (Arch Linux)

Este repo pasó de un instalador bash a una configuración declarativa con **Nix**:

- **Home Manager standalone** para el userland, dotfiles y packs.
- **system-manager** para archivos de `/etc` y unidades systemd.
- **Arch Linux + pacman** para el sistema base (kernel, drivers, bootloader, servicios).
- **Neovim queda independiente**: su paquete y plugins no se gestionan con Nix.

## Estructura

El repo refleja `$HOME` para todo lo que se enlaza:

```text
.config/    -> ~/.config
.local/bin/ -> ~/.local/bin (archivo por archivo)
.local/share/ -> ~/.local/share
etc/        -> /etc (vía system-manager)
```

Las configuraciones y scripts se enlazan al repo con `mkOutOfStoreSymlink`, así que editarlos no requiere `home-manager switch`.

Excepciones:

- `~/.config/zsh`: Home Manager genera `.zshrc` y `.zshenv`; se enlazan solo `init.zsh` y `aliases.zsh`.
- `~/.config/fontconfig`: Home Manager genera `fonts.conf`; se enlaza solo `conf.d/50-user.conf`.
- `/etc`: system-manager no tiene un equivalente a `mkOutOfStoreSymlink`; `etc/` es la fuente, pero aplicar cambios requiere `system-manager switch`.

## Estado actual

- Bootloader: **systemd-boot** (no GRUB). El tema GRUB viejo fue eliminado.
- Login: **greetd + tuigreet** activo; SDDM eliminado.
- Red: **iwd** como Wi-Fi principal. `NetworkManager` queda instalado y apagado; cuando lo levantes para la universidad usa iwd como backend. `systemd-networkd` sigue activo: si NetworkManager se pelea por la interfaz, hay que parar networkd mientras lo uses.
  ```bash
  sudo systemctl stop systemd-networkd
  sudo systemctl start NetworkManager
  # volver a iwd/networkd
  sudo systemctl stop NetworkManager
  sudo systemctl start systemd-networkd
  ```
- Packs actuales: `core` siempre, `daily` + `dev` + `games` activos; `hacking` apagado.
- Docker: solo cliente/plugins en `dev`; el daemon se resuelve aparte (rootless o manual con `dockerd`).
- Audio: las configs de WirePlumber ahora están versionadas en `.config/wireplumber/`.

## Comandos

```bash
# Home Manager (fijado al flake.lock)
nix run .#home-manager -- switch --flake .#demian@arch -b backup

# system-manager: validar sin tocar /etc
sudo nix run .#system-manager -- build --flake .#arch

# system-manager
sudo nix run .#system-manager -- switch --flake .#arch --sudo

# Checks previos
./bootstrap/check.sh

# Rollback de Home Manager
home-manager generations
home-manager rollback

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
git add .config .local etc flake.nix flake.lock packs.nix lib home system bootstrap PACKS.md README.md
```

## P0: aplicar system-manager y cambiar el login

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
sudo ./bootstrap/net-mode.sh status
sudo ./bootstrap/net-mode.sh home
sudo ./bootstrap/net-mode.sh university
```

`home` usa iwd + systemd-networkd. `university` usa NetworkManager con iwd como backend.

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

`bootstrap/arch.sh` instala la lista delta de `bootstrap/pacman-base.txt` con `pacman -S --needed` (sin hacer un upgrade completo), cambia el shell a zsh, arranca `nix-daemon`/iwd/Bluetooth, activa flakes, valida `system-manager build`, hace backup de los archivos de `/etc` que system-manager va a tomar y recién ahí aplica Home Manager + system-manager.

**Revisarlo antes de ejecutarlo**, especialmente la parte que mueve archivos de `/etc`. No está pensado para correrlo en el sistema actual.

Los dos scripts comparten `bootstrap/lib.sh`: backup de `/etc`, validación/aplicación de system-manager, cambio de login y setup de GPU. También dejan `experimental-features` en `/etc/nix/nix.conf`.

## Notas

- Hyprland, portal, Waybar, Wofi, SwayNC, Kitty, zsh, Neovim y Steam siguen en pacman por acoplamiento al sistema. Nix gestiona su configuración.
- Dolphin, Zotero y Zoom también quedan en pacman/AUR: Dolphin por KDE/KIO, Zotero por el Firefox ESR inseguro de nixpkgs y Zoom porque el paquete está roto. Para AUR hace falta `yay` u otro helper.
- Steam queda fuera del bootstrap porque requiere `multilib`; se instala a mano después de habilitarlo.
- `cups`, `hplip` y `reflector` se conservan: CUPS para imprimir, HPLIP si la impresora es HP, y reflector para mantener actualizada la lista de servidores de pacman.
- `code` de pacman fue eliminado; VS Code de Microsoft se instala con el pack `dev` como `vscode`.
- system-manager solo toca `/etc` y systemd. `/boot` y systemd-boot quedan manuales.
- Los scripts de Hyprland se enlazan directamente desde `.local/bin/` al repo; `work_flow` solo se enlaza si `dev` está activo.
- Las configs de WirePlumber se instalan desde `.config/wireplumber/`.
- Home Manager en Arch avisa que falta el setup de GPU para paquetes Nix. El script aparece en la salida de `home-manager switch` y requiere sudo; sin eso, las apps GUI de Nix pueden no tener aceleración.
- `PACKS.md` es la fuente de verdad de la taxonomía de paquetes.
- `bootstrap/check.sh` valida sintaxis, flake, Home Manager y system-manager antes de un switch.
