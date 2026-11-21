{
  config,
  pkgs,
  ...
}:
{
  imports = [
    ../packs.nix
    ./packs.nix
    ./packs/core
    ./packs/daily.nix
    ./packs/dev
    ./packs/games.nix
    ./packs/hacking
    ./modules/wm.nix
    ./modules/apps.nix
    ./modules/audio.nix
    ./modules/shell.nix
    ./modules/fonts.nix
    ./modules/cursor.nix
    ./modules/scripts.nix
  ];

  home.username = "demian";
  home.homeDirectory = "/home/demian";
  home.stateVersion = "26.05";

  # Requerido por Home Manager en distribuciones que no son NixOS.
  targets.genericLinux.enable = true;

  programs.home-manager.enable = true;

  nixpkgs.config.allowUnfree = true;

  # Neovim queda intencionalmente fuera de Nix:
  # su paquete y sus plugins se manejan con vim.pack/Mason.
}
