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

    # Luciole comes from its own flake (see flake.nix).
    # Zotero and Zoom stay in AUR: Zotero because nixpkgs pulls in an
    # insecure Firefox ESR, and Zoom because the nixpkgs package is broken.
  };
}
