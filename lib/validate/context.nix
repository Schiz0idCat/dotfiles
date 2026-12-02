# Shared context and safe lookups for validation modules.
{
  lib,
  packs,
  units,
  capabilities,
  providers,
}:
let
  isStringList = value: builtins.isList value && lib.all builtins.isString value;
  isNonEmptyString = value: builtins.isString value && value != "";
  isOptionalString = value: builtins.isNull value || builtins.isString value;

  unknownKeys =
    allowed: value:
    if builtins.isAttrs value then
      lib.subtractLists allowed (builtins.attrNames value)
    else
      [ "<not-an-attrset>" ];

  alwaysPacks = if isStringList packs.always then packs.always else [ ];
  knownPacks = if isStringList packs.known then packs.known else [ ];
  packNames = alwaysPacks ++ knownPacks;
  packUnits = if builtins.isAttrs packs.units then packs.units else { };

  unitNames = builtins.attrNames units.nix ++ builtins.attrNames units.pacman;
  capabilityNames = builtins.attrNames capabilities;

  unitValue =
    name: if builtins.hasAttr name units.nix then units.nix.${name} else units.pacman.${name};
  capabilityValue = name: capabilities.${name};

  unitMeta = name: if builtins.isAttrs (unitValue name) then unitValue name else { };
  capabilityMeta =
    name: if builtins.isAttrs (capabilityValue name) then capabilityValue name else { };

  stringListOrEmpty = value: if isStringList value then value else [ ];

  safeUnitMeta =
    name:
    if builtins.hasAttr name units.nix then
      unitMeta name
    else if builtins.hasAttr name units.pacman then
      unitMeta name
    else
      { };

  safeRequires = name: stringListOrEmpty (safeUnitMeta name).requires or [ ];
  safeProvides = name: stringListOrEmpty (safeUnitMeta name).provides or [ ];
  safeCapabilityRequires =
    name:
    if builtins.hasAttr name capabilities then
      stringListOrEmpty (capabilityMeta name).requires or [ ]
    else
      [ ];
  safeCapabilityProviders =
    name:
    if builtins.hasAttr name capabilities then
      stringListOrEmpty (capabilityMeta name).providers or [ ]
    else
      [ ];

  packUnitRefs = builtins.attrNames packUnits;
  listedPackUnits = lib.concatMap (pack: stringListOrEmpty (packUnits.${pack} or [ ])) packUnitRefs;

  duplicatedUnits = lib.filter (name: lib.count (candidate: candidate == name) unitNames > 1) (
    lib.unique unitNames
  );

  declaredPacmanPackages = lib.mapAttrsToList (name: _: (unitMeta name).package or "") units.pacman;
  duplicatedPacmanPackages = lib.filter (
    package: lib.count (candidate: candidate == package) declaredPacmanPackages > 1
  ) (lib.unique declaredPacmanPackages);

  providerScopes = [
    "system"
    "home"
  ];

  providerEntries = lib.concatMap (
    scope:
    let
      providerScope = providers.${scope} or { };
      providersForScope = if builtins.isAttrs providerScope then providerScope else { };
    in
    lib.mapAttrsToList (
      name: provider:
      let
        isProvider = builtins.isAttrs provider;
        metaOk = isProvider && provider ? meta && builtins.isAttrs provider.meta;
        meta = if metaOk then provider.meta else { };
        module = if isProvider then provider.module or null else null;
      in
      {
        inherit
          scope
          name
          metaOk
          meta
          module
          ;
      }
    ) providersForScope
  ) providerScopes;

  effectCapabilities = lib.filter (name: (capabilityMeta name).effects or true) capabilityNames;

  referencedUnits = lib.unique (
    listedPackUnits ++ lib.concatMap (name: safeCapabilityProviders name) capabilityNames
  );
  orphanUnits = lib.filter (
    name: !(builtins.elem name referencedUnits) && !((safeUnitMeta name).internal or false)
  ) unitNames;

  referencedCapabilities = lib.unique (
    lib.concatMap (name: safeRequires name) unitNames
    ++ lib.concatMap (name: safeCapabilityRequires name) capabilityNames
  );
  orphanCapabilities = lib.filter (
    name: !(builtins.elem name referencedCapabilities) && !((capabilityMeta name).internal or false)
  ) capabilityNames;
in
{
  inherit
    lib
    packs
    units
    capabilities
    providers
    isStringList
    isNonEmptyString
    isOptionalString
    unknownKeys
    alwaysPacks
    knownPacks
    packNames
    packUnits
    unitNames
    capabilityNames
    unitValue
    capabilityValue
    unitMeta
    capabilityMeta
    stringListOrEmpty
    safeUnitMeta
    safeRequires
    safeProvides
    safeCapabilityRequires
    safeCapabilityProviders
    packUnitRefs
    listedPackUnits
    duplicatedUnits
    declaredPacmanPackages
    duplicatedPacmanPackages
    providerScopes
    providerEntries
    effectCapabilities
    referencedUnits
    orphanUnits
    referencedCapabilities
    orphanCapabilities
    ;
}
