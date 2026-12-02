{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  packs = import ../lib/packs;
  packNames = packs.always ++ packs.known;
  packDirs = builtins.attrNames (
    lib.filterAttrs (_: type: type == "directory") (builtins.readDir ./packs)
  );
in
{
  imports = [
    inputs.luciole.homeModules.default
    ../packs.nix
    ./packs-module.nix
  ]
  ++ map (pack: ./packs/${pack}) (packs.always ++ packs.known)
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
    ./providers
  ];

  home.username = "demian";
  home.homeDirectory = "/home/demian";
  home.stateVersion = "26.05";

  # Spotifast's test build and parallel Rust compilation exhaust this host.
  my.buildProfile = "low-memory";

  # Required by Home Manager on non-NixOS distributions.
  targets.genericLinux.enable = true;

  programs.home-manager.enable = true;
  programs.luciole.enable = true;

  assertions = [
    {
      assertion = lib.all (pack: builtins.elem pack packDirs) packNames;
      message = "home/packs: missing module directory for a declared pack";
    }
    {
      assertion = lib.all (dir: builtins.elem dir packNames) packDirs;
      message = "home/packs: directory not declared in lib/packs (always or known)";
    }
    {
      assertion = lib.all (pack: builtins.pathExists ./packs/${pack}/default.nix) packNames;
      message = "home/packs: missing default.nix for a declared pack";
    }
  ];

  nixpkgs.config.allowUnfreePredicate =
    pkg:
    builtins.elem (lib.getName pkg) [
      "brave"
      "discord"
      "discord-unwrapped"
      "obsidian"
      "spotify"
      "zoom"
    ];
}
