# Arquitectura

Este documento explica cómo está armado el repo, por qué se tomó cada decisión y cómo extenderlo sin romper el modelo.

## Objetivo

- **Arch Linux** sigue siendo el sistema base: kernel, drivers, bootloader, systemd y paquetes del sistema.
- **Home Manager standalone** gestiona el userland: paquetes de usuario, dotfiles, shell, fuentes y scripts.
- **system-manager** gestiona una parte de `/etc` y unidades systemd.
- **El repo es la fuente de verdad** de todo lo editable. Lo que se puede enlazar, se enlaza; lo que no, se documenta como excepción.

### No objetivos

- Reemplazar Arch por NixOS.
- Gestionar `/boot`, el kernel o los drivers desde Nix.
- Gestionar todo `/etc`: solo los archivos declarados.
- Gestionar Neovim, Steam o apps AUR con Nix.
- Guardar secretos en el repo.

## Capas

| Capa | Herramienta | Qué maneja |
|---|---|---|
| Sistema base | `pacman` | kernel, firmware, bootloader, systemd, Hyprland, Kitty, zsh, Neovim, CUPS |
| Userland | Home Manager | paquetes de usuario, dotfiles, packs, fuentes, scripts |
| `/etc` | system-manager | greetd, teclado, red, zram, `environment` y unidades |
| Orquestación | `flake.nix` / `flake.lock` | versiones de Home Manager, system-manager y nixpkgs |

## Flujo de una edición

| Cambio | Qué hacer |
|---|---|
| Un dotfile en `.config/` | Editar el archivo; el symlink ya apunta al repo |
| Un script en `.local/bin/` | Editar el archivo; el symlink ya apunta al repo |
| Un paquete de usuario | Editar `home/packs/<pack>/` y ejecutar `home-manager switch` |
| Un pack activo | Editar `packs.nix` y ejecutar `home-manager switch` |
| Un archivo de `/etc` | Editar `etc/...`, declararlo en `system/*.nix` y ejecutar `system-manager switch` |
| El bootstrap | Editar `bootstrap/` y probar en una VM |

## Modelo de symlinks

`home/modules/dotfile.nix` define:

```nix
options.my.dotfilesDir = lib.mkOption {
  type = lib.types.str;
  default = "${config.home.homeDirectory}/dotfiles";
};

options.my.dotfile = lib.mkOption {
  type = lib.types.raw;
  default = path:
    config.lib.file.mkOutOfStoreSymlink "${config.my.dotfilesDir}/${path}";
};
```

`mkOutOfStoreSymlink` crea un enlace directo al repo, no una copia en el **store de Nix** (`/nix/store`, la carpeta donde Nix guarda paquetes y archivos inmutables).

Consecuencias:

- Editar un dotfile o script no requiere `home-manager switch`.
- El repo no puede moverse sin actualizar `my.dotfilesDir`.
- El recolector de basura de Nix no borra el repo, porque el enlace no apunta al store.
- Solo se enlaza lo declarado en los módulos; no todo `$HOME` está gestionado.

### Excepciones

- `~/.config/zsh`: Home Manager genera `.zshrc` y `.zshenv`; se enlazan solo `init.zsh` y `aliases.zsh`.
- `~/.config/fontconfig`: Home Manager genera `fonts.conf`; se enlaza solo `conf.d/50-user.conf`.
- `~/.config/oh-my-posh`: se enlaza solo el tema; el binario y el resto de la configuración los maneja Home Manager.

## Modelo de `/etc`

system-manager toma los archivos de `etc/` y crea symlinks desde `/etc` al store de Nix:

```text
/etc/greetd/config.toml -> /nix/store/...-config.toml
```

No hay un equivalente a `mkOutOfStoreSymlink`. Por eso editar `etc/` **sí** requiere:

```bash
sudo nix run .#system-manager -- switch --flake .#arch --sudo
```

Solo se gestionan los archivos declarados en `system/*.nix`:

- `greetd/config.toml` y `greetd/start-hyprland`
- `vconsole.conf` y `X11/xorg.conf.d/00-keyboard.conf`
- `NetworkManager/conf.d/10-iwd.conf`
- `systemd/network/20-ethernet.network`, `20-wlan.network`, `20-wwan.network`
- `systemd/zram-generator.conf`
- `environment`
- unidades y `tmpfiles.d` que agregue system-manager

El resto de `/etc` sigue siendo de Arch o se configura a mano.

Las configuraciones de red usan `replaceExisting = true` para que el primer switch pueda reemplazar los archivos que ya existan. Los backups de `/etc` se guardan en `/var/backups/nix-*` y se restauran con `bootstrap/restore-etc.sh`.

`/boot` y systemd-boot quedan fuera: se gestionan a mano.

## Sistema de packs

- `core` siempre se importa.
- `packs.nix` decide qué packs de usuario están activos.
- `lib/packs.nix` contiene la lista de packs válidos; el tipo `enum` evita typos.
- Cada pack usa `lib.mkIf (builtins.elem "<pack>" config.my.enabledPacks)`.
- `work_flow` es el único archivo condicionado: solo existe si `dev` está activo.

Packs actuales: `core`, `daily`, `dev`, `games`, `hacking`.

### Cómo agregar un pack

1. Crear `home/packs/mipack/default.nix`:

```nix
{ config, lib, pkgs, ... }:
{
  config = lib.mkIf (builtins.elem "mipack" config.my.enabledPacks) {
    home.packages = with pkgs; [
      # paquetes
    ];
  };
}
```

2. Agregarlo a `lib/packs.nix`:

```nix
known = [ "daily" "dev" "games" "hacking" "mipack" ];
```

3. Importarlo en `home/demian.nix`:

```nix
./packs/mipack
```

4. Activarlo en `packs.nix` y ejecutar `home-manager switch`.

5. Documentarlo en `PACKS.md` y registrar el cambio en `CHANGELOG.md`.

## Cómo extender

### Agregar un paquete de usuario

- Si pertenece a un pack existente, agregarlo al módulo correspondiente.
- Si es transversal y siempre va, va en `home/packs/core/packages.nix`.
- Si es de un pack apagado, respetar el `mkIf`.

### Agregar un módulo

1. Crear `home/modules/mimodulo.nix`.
2. Importarlo en `home/demian.nix`.
3. Si enlaza archivos del repo, usar `config.my.dotfile`.
4. Si genera archivos que Home Manager también genera, enlazar solo el fragmento propio.

### Agregar un archivo a `/etc`

1. Poner el archivo en `etc/...`.
2. Declararlo en `system/<área>.nix` con `environment.etc."ruta".source = ../etc/...;`.
3. Si el archivo ya existe y no es un symlink de system-manager, evaluar `replaceExisting = true`.
4. Agregarlo a `managed_etc_files` en `bootstrap/lib.sh` si el bootstrap tiene que respaldarlo.
5. Probar con `nix run .#system-manager -- build --flake .#arch` antes del switch.

### Agregar un paquete no libre

`home/demian.nix` usa `allowUnfreePredicate` con una lista de nombres. Para agregar uno:

1. Buscar el nombre con `lib.getName pkgs.<paquete>` o el error de evaluación.
2. Agregarlo a la lista.
3. Ejecutar `home-manager switch`.

### Agregar un script

1. Crear el script en `.local/bin/`.
2. Enlazarlo en `home/modules/scripts.nix`.
3. Si depende de un pack, usar `lib.optionalAttrs` como `work_flow`.
4. Documentar sus dependencias externas (`grim`, `magick`, `playerctl`, etc.).

### Dependencias de los scripts

| Script | Depende de |
|---|---|
| `panels.sh` | `grim`, `magick` |
| `power.sh` | `hostnamectl`, batería en `/sys/class/power_supply` |
| `player.sh` | `playerctl` |
| `bluetooth.sh` | `bluetoothctl` |
| `network.sh` | `ip`, `awk` |
| `hdmi-audio` | `pactl` |
| `work_flow` | `kitty`, `lazygit`, `nvim`, `opencode` |

Los scripts son symlinks al repo, no wrappers: dependen del `PATH` del sistema.

## Excepciones

| Tema | Decisión |
|---|---|
| Neovim | Queda independiente, con `vim.pack` y Mason; no se gestiona con Nix |
| Steam | Queda en pacman por 32 bits, FHS y drivers; requiere `multilib` |
| Dolphin | Queda en pacman por integración KDE/KIO |
| Zotero | Queda en AUR porque nixpkgs arrastra un Firefox ESR inseguro |
| Zoom | Queda en AUR porque el paquete de nixpkgs está roto |
| CUPS / HPLIP / reflector | Quedan en pacman; CUPS se habilita aparte |
| Huérfanos de pacman | No se limpian; hay formateo previsto |
| GPU | Home Manager usa `non-nixos-gpu-setup`; ya está aplicado |
| `/boot` | Manual; no se gestiona desde Nix |

## Flake

Entradas:

- `nixpkgs`: `nixos-unstable`.
- `home-manager`: `master`, siguiendo el nixpkgs del flake.
- `system-manager`: `main`, siguiendo el nixpkgs del flake.

Salidas:

- `homeConfigurations."demian@arch"`: configuración de usuario.
- `systemConfigs.arch`: configuración de `/etc`.
- `packages.x86_64-linux.home-manager` y `system-manager`: CLIs fijados al `flake.lock`.
- `formatter.x86_64-linux`: `nixfmt`.

`flake.lock` fija las versiones. Los bootstrap usan `nix run .#home-manager` y `nix run .#system-manager`, no `master`/`main` directo.

## Actualización y rollback

```bash
nix flake update
./bootstrap/check.sh
nix run .#home-manager -- switch --flake .#demian@arch -b backup
sudo nix run .#system-manager -- switch --flake .#arch --sudo
```

- `home.stateVersion` no es la versión de los paquetes. Se deja en `26.05` y solo se cambia siguiendo las notas de Home Manager.
- Home Manager tiene rollback: `home-manager generations` y `home-manager switch --rollback`.
- system-manager no tiene rollback: los backups de `/etc` son la red de seguridad.
- `nix-collect-garbage -d` borra generaciones viejas y paquetes sin referencias. No borra el repo.

## Red

Dos modos:

- **casa**: `iwd` + `systemd-networkd`.
- **universidad**: `NetworkManager` con backend `iwd`.

```bash
./bootstrap/net-mode.sh status
sudo ./bootstrap/net-mode.sh home
sudo ./bootstrap/net-mode.sh university
```

El cambio es persistente: habilita/deshabilita los servicios correspondientes.

En una instalación nueva, `archinstall` puede dejar NetworkManager activo. El bootstrap no fuerza el modo; después de entrar, ejecutar `sudo ./bootstrap/net-mode.sh home` y conectar el Wi-Fi con `iwctl` si hace falta.

## Validación

`bootstrap/check.sh` valida:

- sintaxis de todos los scripts de `bootstrap/`;
- whitespace de git;
- presencia de los documentos principales;
- `nix flake check`;
- evaluación de Home Manager y system-manager.

La prueba de fuego es una instalación en VM siguiendo `INSTALL.md`. El estado actual de validación está en `README.md`.

## Rama y merge

- Rama de trabajo: `nix-migration`.
- `main` queda intacto.
- `INSTALL.md` clona `nix-migration` hasta que se haga el merge.
- Antes del merge: prueba en VM, reinicio real y CUPS. La documentación P4 ya está.
