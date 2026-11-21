{
  lib,
  ...
}:
{
  options.my.enabledPacks = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ "daily" ];
    description = "Packs de usuario activos además de core";
  };
}
