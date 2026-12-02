# Build the dependency graph for a set of optional packs.
# This module only wires pure data; it does not know about system effects.
{ lib, enabledPacks }:
let
  packs = import ./packs;
  units = import ./units;
  capabilities = import ./capabilities;
  providers = import ./providers.nix;

  activePacks = packs.always ++ enabledPacks;

  resolver = import ./resolver.nix {
    inherit
      lib
      packs
      units
      capabilities
      activePacks
      ;
  };

  validation = import ./validate {
    inherit
      lib
      packs
      units
      capabilities
      providers
      ;
  };
in
{
  inherit
    packs
    units
    capabilities
    providers
    activePacks
    resolver
    validation
    ;
}
