{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  packs = import ../lib/packs.nix;
in
{
  imports = [
    inputs.luciole.homeModules.default
    ../packs.nix
    ./packs.nix
    ./packs/core
  ]
  ++ map (pack: ./packs/${pack}) packs.known
  ++ [
    ./modules/wm.nix
    ./modules/apps.nix
    ./modules/audio.nix
    ./modules/dotfile.nix
    ./modules/file-manager.nix
    ./modules/shell
    ./modules/fonts.nix
    ./modules/cursor.nix
    ./modules/theme.nix
    ./modules/scripts.nix
  ];

  home.username = "demian";
  home.homeDirectory = "/home/demian";
  home.stateVersion = "26.05";

  # Required by Home Manager on non-NixOS distributions.
  targets.genericLinux.enable = true;

  programs.home-manager.enable = true;
  programs.luciole.enable = true;

  nixpkgs.config.allowUnfreePredicate =
    pkg:
    builtins.elem (lib.getName pkg) [
      "brave"
      "discord"
      "discord-unwrapped"
      "obsidian"
      "spotify"
      "vscode"
      "zoom"
    ];
}
