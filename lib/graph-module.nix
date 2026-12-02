# Options and config shared by Home Manager and system-manager.
# The importer must define `my.enabledPacks` with the packs it wants active.
{ config, lib, ... }:
let
  graph = import ./graph.nix {
    inherit lib;
    enabledPacks = config.my.enabledPacks;
  };

  packNames = graph.packs.always ++ graph.packs.known;
in
{
  options.my.packEnabled = lib.mkOption {
    type = lib.types.submodule {
      options = lib.genAttrs packNames (
        _:
        lib.mkOption {
          type = lib.types.bool;
          default = false;
        }
      );
    };
    default = { };
    internal = true;
    description = "Derived active state for each pack";
  };

  options.my.activeUnits = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    internal = true;
    description = "Units required by the active packs and their capabilities";
  };

  options.my.activeNixUnits = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    internal = true;
    description = "Active units provided by Nix";
  };

  options.my.activePacmanUnits = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    internal = true;
    description = "Active units provided by pacman";
  };

  options.my.activeCapabilities = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    internal = true;
    description = "Capabilities required by the active units";
  };

  options.my.capabilityProviders = lib.mkOption {
    type = lib.types.attrsOf (lib.types.nullOr lib.types.str);
    default = { };
    internal = true;
    description = "Selected unit provider for each active capability";
  };

  config = {
    my.packEnabled = lib.genAttrs packNames (pack: builtins.elem pack graph.activePacks);
    my.activeUnits = graph.resolver.units;
    my.activeNixUnits = graph.resolver.nixUnits;
    my.activePacmanUnits = graph.resolver.pacmanUnits;
    my.activeCapabilities = graph.resolver.capabilities;
    my.capabilityProviders = graph.resolver.providerSelections;

    assertions = graph.validation;
  };
}
