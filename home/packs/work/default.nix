{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf config.my.packEnabled.work {
    home.packages = [ pkgs.zoom-us ];
  };
}
