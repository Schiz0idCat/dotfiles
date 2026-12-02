# Resolve active packs into the units and capabilities they require.
# This module only knows about names; system and home providers apply effects.
{
  lib,
  packs,
  units,
  capabilities,
  activePacks,
}:
let
  unitMeta =
    name:
    if builtins.hasAttr name units.nix then
      units.nix.${name} // { manager = "nix"; }
    else if builtins.hasAttr name units.pacman then
      units.pacman.${name} // { manager = "pacman"; }
    else
      throw "lib/resolver.nix: unknown unit '${name}'";

  capabilityMeta =
    name:
    if builtins.hasAttr name capabilities then
      capabilities.${name}
    else
      throw "lib/resolver.nix: unknown capability '${name}'";

  directUnits = lib.concatMap (pack: packs.units.${pack} or [ ]) activePacks;

  selectProvider =
    activeUnitNames: capability:
    let
      providers = (capabilityMeta capability).providers or [ ];
      activeProviders = lib.filter (provider: builtins.elem provider activeUnitNames) providers;
    in
    if providers == [ ] then
      null
    else if activeProviders != [ ] then
      builtins.head activeProviders
    else
      builtins.head providers;

  step =
    state:
    let
      unitCapabilities = lib.concatMap (name: (unitMeta name).requires or [ ]) state.units;
      capabilityCapabilities = lib.concatMap (
        name: (capabilityMeta name).requires or [ ]
      ) state.capabilities;
      selections = lib.genAttrs state.capabilities (capability: selectProvider state.units capability);
      selectedProviders = lib.filter (provider: provider != null) (builtins.attrValues selections);
    in
    {
      units = lib.unique (state.units ++ selectedProviders);
      capabilities = lib.unique (state.capabilities ++ unitCapabilities ++ capabilityCapabilities);
    };

  resolve =
    state:
    let
      next = step state;
    in
    if next.units == state.units && next.capabilities == state.capabilities then
      state
    else
      resolve next;

  final = resolve {
    units = lib.unique directUnits;
    capabilities = [ ];
  };

  selectedProvidersByCapability = lib.genAttrs final.capabilities (
    capability: selectProvider final.units capability
  );

  sortedUnits = lib.sort (a: b: a < b) final.units;
  sortedCapabilities = lib.sort (a: b: a < b) final.capabilities;
in
{
  units = sortedUnits;
  capabilities = sortedCapabilities;
  providerSelections = selectedProvidersByCapability;
  nixUnits = builtins.filter (name: (unitMeta name).manager == "nix") sortedUnits;
  pacmanUnits = builtins.filter (name: (unitMeta name).manager == "pacman") sortedUnits;
}
