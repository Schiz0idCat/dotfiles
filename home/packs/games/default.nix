{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf config.my.packEnabled.games {
    home.packages = with pkgs; [
      minigalaxy
    ];

    # Steam is a pacman unit: lib/units/pacman/steam.nix.
  };
}
