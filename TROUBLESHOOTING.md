# Troubleshooting

Guía de diagnóstico para los problemas más probables. Ejecutar los comandos desde el repo (`/home/demian/dotfiles`) salvo que se indique otra cosa.

## Diagnóstico general

```bash
./bootstrap/check.sh
git status --short
nix flake check --no-build
```

Si el problema es de arranque, entrar por TTY con `Ctrl+Alt+F2`.

## greetd no arranca o no abre Hyprland

```bash
systemctl status greetd
journalctl -u greetd -n 50
cat /etc/greetd/config.toml
ls -l /etc/greetd/start-hyprland
```

El `config.toml` tiene que apuntar a:

```text
--cmd /etc/greetd/start-hyprland
```

Si el archivo no existe o no es ejecutable:

```bash
sudo nix run .#system-manager -- switch --flake .#arch --sudo
```

Para entrar sin greetd, desde una TTY:

```bash
Hyprland
```

Si Hyprland tampoco arranca, revisar:

```bash
journalctl --user -n 100
```

## Sin red

```bash
./bootstrap/net-mode.sh status
ip -brief addr
```

Modo casa:

```bash
sudo ./bootstrap/net-mode.sh home
iwctl
```

Dentro de `iwctl`:

```text
station list
station wlan0 scan
station wlan0 get-networks
station wlan0 connect <SSID>
```

Modo universidad:

```bash
sudo ./bootstrap/net-mode.sh university
nmcli device wifi list
nmcli device wifi connect <SSID> password <clave>
```

No levantar `systemd-networkd` y `NetworkManager` al mismo tiempo sobre la misma interfaz.

Si el problema empezó después de un switch de system-manager:

```bash
sudo ./bootstrap/restore-etc.sh --list
sudo ./bootstrap/restore-etc.sh /var/backups/nix-...
sudo systemctl restart systemd-networkd
```

## Audio o micrófono

```bash
systemctl --user status pipewire pipewire-pulse wireplumber
wpctl status
wpctl get-volume @DEFAULT_AUDIO_SINK@
wpctl get-volume @DEFAULT_AUDIO_SOURCE@
```

Si no hay sink o source:

```bash
systemctl --user restart wireplumber pipewire pipewire-pulse
```

Probar el micrófono:

```bash
timeout 2 pw-record --rate 48000 --channels 1 /tmp/mic-test.wav
ffmpeg -hide_banner -i /tmp/mic-test.wav -af volumedetect -f null -
rm /tmp/mic-test.wav
```

Si `mean_volume` es `-91 dB` o el archivo está vacío, revisar mute y perfil del dispositivo en `wpctl` o `pavucontrol`.

Si el audio falla y el equipo es Intel, evaluar reinstalar `sof-firmware`:

```bash
sudo pacman -S sof-firmware
```

## CUPS no imprime

```bash
systemctl status cups
systemctl is-enabled cups
lpstat -p -d
lpinfo -v
```

Habilitar el servicio:

```bash
sudo systemctl enable --now cups
```

Si es HP:

```bash
sudo hp-setup -i
```

o abrir `http://localhost:631` en el navegador.

Revisar logs:

```bash
journalctl -u cups -n 50
```

## Home Manager falla

```bash
nix flake check --no-build
nix run .#home-manager -- switch --flake .#demian@arch -b backup
```

Si el error es de evaluación, el mensaje suele indicar el archivo y la opción. Si el error es de activación, revisar `home-manager generations`.

Volver a una generación anterior:

```bash
home-manager generations
home-manager switch --rollback
```

Si `home-manager` no está en el `PATH`, usar el paquete fijado:

```bash
nix run .#home-manager -- generations
nix run .#home-manager -- switch --rollback
```

## system-manager falla o `/etc` quedó raro

Validar sin tocar `/etc`:

```bash
nix run .#system-manager -- build --flake .#arch
```

Aplicar:

```bash
sudo nix run .#system-manager -- switch --flake .#arch --sudo
```

system-manager no tiene rollback. Restaurar desde backup:

```bash
sudo ./bootstrap/restore-etc.sh --list
sudo ./bootstrap/restore-etc.sh /var/backups/nix-arch-...
```

Desactivar lo aplicado:

```bash
sudo nix run .#system-manager -- deactivate
```

**Cuidado:** `deactivate` remueve toda la configuración gestionada, incluido greetd. Usarlo desde una TTY o en una VM, no desde una sesión gráfica que dependa de esos archivos.

Después de restaurar, revisar greetd y la red antes de reiniciar.

## El store de Nix creció demasiado

```bash
du -sh /nix/store
home-manager generations
home-manager expire-generations '-14 days'
nix-collect-garbage -d
```

No borrar `/nix/store` a mano. El recolector respeta las generaciones y los symlinks activos.

## VS Code no es el correcto

```bash
command -v code
code --version
pacman -Q code 2>/dev/null || echo "code de pacman no instalado"
```

Tiene que apuntar a:

```text
/home/demian/.local/state/nix/profile/bin/code
```

Si apunta a `/usr/bin/code`, queda el paquete viejo de pacman:

```bash
sudo pacman -Rns code
```

## `work_flow` no existe

`work_flow` solo se enlaza si el pack `dev` está activo.

```bash
grep -A5 enabledPacks packs.nix
nix run .#home-manager -- switch --flake .#demian@arch -b backup
ls -l ~/.local/bin/work_flow
```

Si `dev` está activo y el switch terminó bien, el symlink tiene que apuntar al repo.

## GPU o apps GUI de Nix sin aceleración

```bash
ls -l /run/opengl-driver
nix shell nixpkgs#mesa-demos -c glxinfo -B
```

El renderer tiene que mostrar la GPU real (por ejemplo, `Mesa Intel(R) Graphics`).

Si no existe `/run/opengl-driver`, ejecutar el setup de GPU:

```bash
gpu_setup="$(for d in /nix/store/*-non-nixos-gpu; do
  if [ -x "$d/bin/non-nixos-gpu-setup" ]; then
    echo "$d/bin/non-nixos-gpu-setup"
    break
  fi
done)"
if [ -n "$gpu_setup" ]; then
  sudo "$gpu_setup"
else
  echo "No encontré non-nixos-gpu-setup; ejecutar bootstrap/lib.sh setup_gpu"
fi
```

## La instalación en VM falla

- Usar un snapshot antes de `bootstrap/arch.sh`.
- Revisar el mensaje exacto: el script corta en el primer error.
- Si falla `pacman`, revisar `bootstrap/pacman-base.txt`.
- Si falla `system-manager build`, revisar `system/*.nix`.
- Si falla la activación, entrar por TTY y restaurar el snapshot.
- No probar `restore-etc.sh` en la máquina real sin backup.

## Emergencia: no hay login gráfico

1. `Ctrl+Alt+F2`.
2. Iniciar sesión como `demian`.
3. Revisar `systemctl status greetd`.
4. Arrancar `Hyprland` a mano.
5. Si hay red, aplicar el switch que falte.

No se sugiere volver a SDDM: ya no está instalado.
