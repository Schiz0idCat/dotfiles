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

    my.packPackages.games = [
      {
        manager = "pacman";
        package = "steam";
      }
    ];
  };
}
