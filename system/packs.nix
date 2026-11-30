{ config, lib, ... }:
let
  packs = import ../lib/packs.nix;
  activePacks = [ "core" ] ++ config.my.enabledPacks;
in
{
  options.my.enabledPacks = lib.mkOption {
    type = lib.types.listOf (lib.types.enum packs.known);
    default = (import ../packs.nix).my.enabledPacks;
    apply = lib.unique;
    description = "Active user packs for the system configuration";
  };

  options.my.requiredSystemRepos = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    internal = true;
    description = "Derived system repositories required by active packs";
  };

  config.my.requiredSystemRepos = import ../lib/system-repos.nix {
    inherit lib packs activePacks;
  };
}
