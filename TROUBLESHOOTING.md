# Troubleshooting

Diagnostics guide for the most likely problems. Run commands from the repo (`/home/demian/dotfiles`) unless stated otherwise.

## General diagnostics

```bash
./bootstrap/check.sh
git status --short
nix flake check --no-build
```

If the problem is at boot, log in through a TTY with `Ctrl+Alt+F2`.

## greetd does not start or does not open Hyprland

```bash
systemctl status greetd
journalctl -u greetd -n 50
cat /etc/greetd/config.toml
ls -l /etc/greetd/start-hyprland
```

`config.toml` must point to:

```text
--cmd /etc/greetd/start-hyprland
```

If the file does not exist or is not executable:

```bash
sudo nix run .#system-manager -- switch --flake .#arch --sudo
```

To log in without greetd, from a TTY:

```bash
Hyprland
```

If Hyprland also fails, check:

```bash
journalctl --user -n 100
```

## No network

```bash
./bootstrap/net-mode.sh status
ip -brief addr
```

Home mode:

```bash
sudo ./bootstrap/net-mode.sh home
iwctl
```

Inside `iwctl`:

```text
station list
station wlan0 scan
station wlan0 get-networks
station wlan0 connect <SSID>
```

University mode:

```bash
sudo ./bootstrap/net-mode.sh university
nmcli device wifi list
nmcli device wifi connect <SSID> password <password>
```

Do not run `systemd-networkd` and `NetworkManager` at the same time on the same interface.

If the problem started after a system-manager switch:

```bash
sudo ./bootstrap/restore-etc.sh --list
sudo ./bootstrap/restore-etc.sh /var/backups/nix-...
sudo systemctl restart systemd-networkd
```

## Audio or microphone

```bash
systemctl --user status pipewire pipewire-pulse wireplumber
wpctl status
wpctl get-volume @DEFAULT_AUDIO_SINK@
wpctl get-volume @DEFAULT_AUDIO_SOURCE@
```

If there is no sink or source:

```bash
systemctl --user restart wireplumber pipewire pipewire-pulse
```

Test the microphone:

```bash
timeout 2 pw-record --rate 48000 --channels 1 /tmp/mic-test.wav
ffmpeg -hide_banner -i /tmp/mic-test.wav -af volumedetect -f null -
rm /tmp/mic-test.wav
```

If `mean_volume` is `-91 dB` or the file is empty, check mute and the device profile in `wpctl` or `pavucontrol`.

If audio fails and the machine is Intel, consider reinstalling `sof-firmware`:

```bash
sudo pacman -S sof-firmware
```

## CUPS does not print

```bash
systemctl status cups
systemctl is-enabled cups
lpstat -p -d
lpinfo -v
```

Enable the service:

```bash
sudo systemctl enable --now cups
```

If it is an HP printer:

```bash
sudo hp-setup -i
```

or open `http://localhost:631` in a browser.

Check the logs:

```bash
journalctl -u cups -n 50
```

## Home Manager fails

```bash
nix flake check --no-build
nix run .#home-manager -- switch --flake .#demian@arch -b backup
```

If the error is an evaluation error, the message usually points to the file and option. If it is an activation error, check `home-manager generations`.

Roll back to a previous generation:

```bash
home-manager generations
home-manager switch --rollback
```

If `home-manager` is not in `PATH`, use the pinned package:

```bash
nix run .#home-manager -- generations
nix run .#home-manager -- switch --rollback
```

## system-manager fails or `/etc` looks wrong

Validate without touching `/etc`:

```bash
nix run .#system-manager -- build --flake .#arch
```

Apply:

```bash
sudo nix run .#system-manager -- switch --flake .#arch --sudo
```

system-manager has no rollback. Restore from backup:

```bash
sudo ./bootstrap/restore-etc.sh --list
sudo ./bootstrap/restore-etc.sh /var/backups/nix-arch-...
```

Deactivate what was applied:

```bash
sudo nix run .#system-manager -- deactivate
```

**Careful:** `deactivate` removes all managed configuration, including greetd. Use it from a TTY or in a VM, not from a graphical session that depends on those files.

After restoring, check greetd and the network before rebooting.

## The Nix store grew too much

```bash
du -sh /nix/store
home-manager generations
home-manager expire-generations '-14 days'
nix-collect-garbage -d
```

Do not delete `/nix/store` by hand. The collector respects generations and active symlinks.

## VS Code is not the right one

```bash
command -v code
code --version
pacman -Q code 2>/dev/null || echo "pacman code not installed"
```

It must point to:

```text
/home/demian/.local/state/nix/profile/bin/code
```

If it points to `/usr/bin/code`, the old pacman package is still there:

```bash
sudo pacman -Rns code
```

## `work_flow` does not exist

`work_flow` is only linked when the `dev` pack is active.

```bash
grep -A5 enabledPacks packs.nix
nix run .#home-manager -- switch --flake .#demian@arch -b backup
ls -l ~/.local/bin/work_flow
```

If `dev` is active and the switch finished successfully, the symlink must point to the repo.

## GPU or Nix GUI apps without acceleration

```bash
ls -l /run/opengl-driver
nix shell nixpkgs#mesa-demos -c glxinfo -B
```

The renderer must show the real GPU (for example, `Mesa Intel(R) Graphics`).

If `/run/opengl-driver` does not exist, run the GPU setup:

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
  echo "non-nixos-gpu-setup not found; run bootstrap/lib.sh setup_gpu"
fi
```

## The VM installation fails

- Use a snapshot before `bootstrap/arch.sh`.
- Read the exact message: the script stops at the first error.
- If `pacman` fails, check `bootstrap/pacman-base.txt`.
- If `system-manager build` fails, check `system/*.nix`.
- If activation fails, log in through a TTY and restore the snapshot.
- Do not test `restore-etc.sh` on the real machine without a backup.

## Emergency: no graphical login

1. `Ctrl+Alt+F2`.
2. Log in as `demian`.
3. Check `systemctl status greetd`.
4. Start `Hyprland` manually.
5. If there is network, apply the missing switch.

Do not switch back to SDDM: it is no longer installed.
