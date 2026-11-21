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
    # Dolphin por integración KDE/KIO, Zotero porque nixpkgs arrastra un
    # Firefox ESR inseguro, y Zoom porque el paquete de nixpkgs está roto.
  };
}
