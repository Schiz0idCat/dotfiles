{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    inputs.luciole.homeModules.default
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
    ./modules/dotfile.nix
    ./modules/shell
    ./modules/fonts.nix
    ./modules/cursor.nix
    ./modules/scripts.nix
  ];

  home.username = "demian";
  home.homeDirectory = "/home/demian";
  home.stateVersion = "26.05";

  # Required by Home Manager on non-NixOS distributions.
  targets.genericLinux.enable = true;

  programs.home-manager.enable = true;
  programs.luciole.enable = true;

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "inode/directory" = "dev.noctalia.luciole.desktop";
    };
  };

  nixpkgs.config.allowUnfreePredicate =
    pkg:
    builtins.elem (lib.getName pkg) [
      "brave"
      "discord"
      "discord-unwrapped"
      "obsidian"
      "spotify"
      "vscode"
    ];

  # Neovim is intentionally kept outside Nix:
  # its package and plugins are managed with vim.pack/Mason.
}
