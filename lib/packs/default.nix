{
  # Packs that are always active.
  always = [ "core" ];

  # Valid optional user packs. `core` is not listed because it is always active.
  known = [
    "daily"
    "dev"
    "games"
    "hacking"
    "university"
    "work"
  ];

  # Units composed by each pack. Units live in lib/units/{nix,pacman}/.
  # Packages without requirements can stay in the pack's home.packages.
  units = {
    daily = [ "spotifast" ];
    games = [ "steam" ];
    university = [ "zotero" ];
  };
}
