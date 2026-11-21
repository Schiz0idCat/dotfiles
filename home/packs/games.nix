{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf (builtins.elem "games" config.my.enabledPacks) {
    # Steam queda en pacman/Flatpak.
    home.packages = with pkgs; [
      minigalaxy
    ];
  };
}
