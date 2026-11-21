{
  imports = [
    ./greetd.nix
    ./keyboard.nix
    ./network.nix
    ./zram.nix
    ./environment.nix
  ];

  system-manager.allowAnyDistro = true;
  nixpkgs.hostPlatform = "x86_64-linux";

  # El bootloader actual es systemd-boot. No se gestiona /boot desde
  # system-manager; el tema GRUB del repo no se usa.
}
