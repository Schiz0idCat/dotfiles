{
  lib,
  ...
}:
let
  packs = import ../lib/packs.nix;
in
{
  options.my.enabledPacks = lib.mkOption {
    type = lib.types.listOf (lib.types.enum packs.known);
    default = [ ];
    description = "Packs de usuario activos además de core";
  };
}
