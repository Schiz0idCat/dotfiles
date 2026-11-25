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

  # The current bootloader is systemd-boot. /boot is not managed by
  # system-manager; the repo GRUB theme is not used.
}
