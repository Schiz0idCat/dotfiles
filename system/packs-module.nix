{ config, lib, ... }:
let
  packs = import ../lib/packs;
  units = import ../lib/units;
  types = import ../lib/types.nix { inherit lib; };
in
{
  imports = [ ../lib/graph-module.nix ];

  options.my.enabledPacks = lib.mkOption {
    type = lib.types.listOf (lib.types.enum packs.known);
    default = (import ../packs.nix).my.enabledPacks;
    apply = lib.unique;
    description = "Active user packs for the system configuration";
  };

  options.my.pacmanPackages = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    internal = true;
    description = "Pacman packages required by active units";
  };

  options.my.requiredSystemRepos = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    internal = true;
    description = "System repositories required by active capabilities";
  };

  options.my.systemPreconditions = lib.mkOption {
    type = lib.types.listOf types.precondition;
    default = [ ];
    internal = true;
    description = "Content preconditions for system-manager-managed files";
  };

  options.my.requiredPaths = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    internal = true;
    description = "Absolute regular files that must exist after package installation";
  };

  options.my.managedEtc = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    internal = true;
    description = "Text-managed /etc paths checked against the live system";
  };

  config = {
    my.pacmanPackages = map (name: units.pacman.${name}.package) config.my.activePacmanUnits;
  };
}
