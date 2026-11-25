{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf (builtins.elem "daily" config.my.enabledPacks) {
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

    # Dolphin, Zotero y Zoom quedan en pacman/AUR:
    # Dolphin for KDE/KIO integration, Zotero because nixpkgs pulls in an
    # insecure Firefox ESR, and Zoom because the nixpkgs package is broken.
  };
}
