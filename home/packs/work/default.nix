{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf config.my.packEnabled.work {
    my.packPackages.work = [
      {
        manager = "nix";
        package = pkgs.zoom-us;
      }
    ];
  };
}
