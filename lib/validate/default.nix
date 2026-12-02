# Assertions shared by Home Manager and system-manager.
# Context and checks are split by responsibility.
{
  lib,
  packs,
  units,
  capabilities,
  providers,
}:
let
  ctx = import ./context.nix {
    inherit
      lib
      packs
      units
      capabilities
      providers
      ;
  };
in
import ./packs.nix ctx
++ import ./units.nix ctx
++ import ./capabilities.nix ctx
++ import ./providers.nix ctx
++ import ./orphans.nix ctx
++ import ./duplicates.nix ctx
