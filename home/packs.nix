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
    description = "Active user packs in addition to core";
  };
}
