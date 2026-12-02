{
  imports = [
    ./greetd.nix
    ./keyboard.nix
    ./network.nix
    ./zram.nix
    ./environment.nix
    ./packs-module.nix
    ./pacman.nix
    ./pam.nix
    ./apply-state.nix
    ./providers
    ./maintenance.nix
  ];

  system-manager.allowAnyDistro = true;
  nixpkgs.hostPlatform = "x86_64-linux";

  # The current bootloader is systemd-boot. /boot is not managed by
  # system-manager; the repo GRUB theme is not used.
}
