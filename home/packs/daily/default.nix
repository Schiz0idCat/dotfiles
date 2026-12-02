{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Keep the Chromium HTTP disk cache bounded; the cleanup timer handles the
  # separate Code Cache directory.
  braveWithCacheLimit = pkgs.brave.override {
    commandLineArgs = "--disk-cache-size=1073741824";
  };
in
{
  config = lib.mkIf config.my.packEnabled.daily {
    home.packages = with pkgs; [
      braveWithCacheLimit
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

    # Spotifast is a Nix unit: lib/units/nix/spotifast.nix.
    # Luciole comes from its own flake (see flake.nix).
  };
}
