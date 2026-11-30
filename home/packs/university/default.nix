{ config, lib, ... }:
{
  config = lib.mkIf config.my.packEnabled.university {
    my.packPackages.university = [
      {
        manager = "pacman";
        package = "zotero";
      }
    ];
  };
}
