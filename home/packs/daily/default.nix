{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf config.my.packEnabled.daily {
    home.packages = with pkgs; [
      brave
      firefox
      spotify
      mpv
      libreoffice
      obsidian
      anki
      discord
      obs-studio
      qbittorrent
      pavucontrol
    ];

    # Luciole comes from its own flake (see flake.nix).
  };
}
