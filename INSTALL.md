# Instalación desde cero

Guía para reconstruir este setup en una Arch Linux nueva. Está pensada para una **VM de prueba** o una instalación limpia, no para el sistema actual.

## Requisitos

- Arch Linux `x86_64`.
- Bootloader **systemd-boot**. El repo no gestiona GRUB ni `/boot`.
- Usuario `demian` con sudo. El repo usa `/home/demian/dotfiles` por defecto.
- Conexión a internet durante todo el proceso.
- Espacio en disco: **30 GB o más**. Nix, TeX Live y las apps de `dev` ocupan bastante.
- `git` instalado para clonar el repo.

Si el usuario no es `demian` o el repo va en otra ruta, hay que ajustar:

- `home/demian.nix` (`home.username`, `home.homeDirectory`).
- `my.dotfilesDir` en `home/modules/dotfile.nix`.
- `USER_NAME` en `bootstrap/arch.sh`.

## 1. Instalar la base con archinstall

Desde el ISO de Arch:

```bash
archinstall
```

Configuración recomendada:

| Opción | Valor |
|---|---|
| Perfil | `minimal` o `server`, **sin escritorio** |
| Bootloader | `systemd-boot` |
| Audio | `pipewire` |
| Red | NetworkManager o iwd; dejar la conexión funcionando |
| Usuario | `demian`, con sudo |
| Paquetes adicionales | `git` |

No hace falta instalar Hyprland ni Nix a mano: el bootstrap los instala. Los dotfiles se clonan en el paso 2.

Reiniciar y entrar como `demian`.

## 2. Clonar el repo

```bash
sudo pacman -S --needed git
git clone -b nix-migration https://github.com/schiz0idcat/dotfiles.git /home/demian/dotfiles
cd /home/demian/dotfiles
```

La rama `nix-migration` es la que tiene la migración. Cuando esté fusionada, alcanza con clonar `main`.

## 3. Ejecutar el bootstrap

```bash
sudo ./bootstrap/arch.sh
```

El script:

1. instala los paquetes de `bootstrap/pacman-base.txt`;
2. cambia el shell a zsh;
3. habilita iwd, Bluetooth, Nix, CUPS, reflector y greetd;
4. activa flakes en `/etc/nix/nix.conf`;
5. valida `system-manager` antes de tocar `/etc`;
6. respalda los archivos de `/etc` que va a reemplazar;
7. aplica Home Manager y system-manager;
8. configura greetd y el setup de GPU;
9. verifica greetd, `start-hyprland` y NetworkManager/iwd.

No fuerza el modo de red y no reinicia solo. Si `archinstall` dejó NetworkManager activo, después del bootstrap ejecutar:

```bash
sudo ./bootstrap/net-mode.sh home
iwctl
```

y conectar el Wi-Fi desde `iwctl`.

## 4. Reiniciar y verificar

```bash
sudo reboot
```

Checklist:

- [ ] greetd muestra el login de `tuigreet`.
- [ ] Hyprland inicia con la configuración del repo.
- [ ] Waybar, Kitty, Wofi y SwayNC funcionan.
- [ ] `./bootstrap/check.sh` termina en `Checks OK`.
- [ ] `./bootstrap/net-mode.sh status` muestra el modo esperado; en modo casa, iwd + systemd-networkd activos.
- [ ] `/etc/systemd/network/20-wlan.network` existe y Wi-Fi obtiene IP por DHCP.
- [ ] `code --version` muestra VS Code desde Nix.
- [ ] `work_flow` existe y abre.
- [ ] `pdflatex`, `biber`, `gcc`, `clangd`, `rustc` y `cargo` funcionan.
- [ ] El audio y el micrófono funcionan sin `sof-firmware`.
- [ ] `nix shell nixpkgs#mesa-demos -c glxinfo -B` muestra el renderer de la GPU.

## 5. Pasos manuales después del bootstrap

### Impresora

CUPS viene instalado y habilitado por el bootstrap. Si no está activo:

```bash
sudo systemctl enable --now cups
```

La impresora se configura aparte:

```bash
sudo hp-setup -i          # si es HP
# o abrir http://localhost:631
```

### Steam

Steam queda en pacman porque Nix en Arch tiene problemas con 32 bits, FHS y drivers. Requiere `multilib`:

Editar `/etc/pacman.conf`, descomentar las líneas de `[multilib]` e `Include`, y después:

```bash
sudo pacman -Syu steam
```

`minigalaxy` sí viene del pack `games` de Nix.

### Zotero y Zoom

Quedan en AUR. Instalar un helper si no existe:

```bash
sudo pacman -S --needed base-devel
git clone https://aur.archlinux.org/yay.git /tmp/yay
cd /tmp/yay && makepkg -si
yay -S zotero zoom
```

### Docker

El cliente está en `dev`, pero el daemon no. Dos opciones:

- rootless con `dockerd-rootless-setuptool.sh`;
- manual: `sudo systemctl start docker`.

## 6. Prueba en VM

La prueba más importante es reconstruir todo en una VM antes de confiar en el bootstrap.

1. Crear una VM con **8 GB de RAM** y **40 GB de disco**.
2. Instalar Arch con `archinstall` siguiendo la sección 1.
3. Tomar un snapshot antes del bootstrap.
4. Clonar el repo y correr `sudo ./bootstrap/arch.sh`.
5. Pasar el checklist de la sección 4.
6. Opcional: probar `bootstrap/restore-etc.sh` dentro de la VM. En la máquina real no se ejecutó.

Si algo falla, restaurar el snapshot y corregir el script antes de volver a probar.

## 7. Recuperación

Guía ampliada: [`TROUBLESHOOTING.md`](TROUBLESHOOTING.md).

Si greetd no arranca, entrar por TTY con `Ctrl+Alt+F2`:

```bash
sudo systemctl status greetd
journalctl -u greetd -n 50
Hyprland          # arranca la sesión a mano
```

Si se rompió `/etc`:

```bash
sudo ./bootstrap/restore-etc.sh --list
sudo ./bootstrap/restore-etc.sh /var/backups/nix-arch-...
```

Si Home Manager quedó roto:

```bash
home-manager generations
home-manager switch --rollback
```

Si no hay red:

```bash
./bootstrap/net-mode.sh status
sudo ./bootstrap/net-mode.sh home
# o
sudo ./bootstrap/net-mode.sh university
```

## Limitaciones conocidas

- `/etc` pasa por el store de Nix; editar `etc/` requiere `system-manager switch`.
- system-manager no tiene rollback propio; los backups son la red de seguridad.
- `/boot` y systemd-boot son manuales.
- Los huérfanos de pacman no se limpian; hay un formateo previsto.
- El repo asume el usuario `demian` y la ruta `/home/demian/dotfiles`.
