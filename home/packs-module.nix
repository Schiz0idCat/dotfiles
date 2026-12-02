{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  packs = import ../lib/packs;
  units = import ../lib/units;
in
{
  imports = [ ../lib/graph-module.nix ];

  options.my.enabledPacks = lib.mkOption {
    type = lib.types.listOf (lib.types.enum packs.known);
    default = [ ];
    apply = lib.unique;
    description = "Active user packs in addition to always-active packs";
  };

  options.my.buildProfile = lib.mkOption {
    type = lib.types.enum [
      "default"
      "low-memory"
    ];
    default = "default";
    description = "Host policy for Nix unit builds";
  };

  config.home.packages = map (
    name: units.nix.${name}.build { inherit pkgs inputs config; }
  ) config.my.activeNixUnits;
}
