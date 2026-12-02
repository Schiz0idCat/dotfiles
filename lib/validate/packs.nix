{
  lib,
  packs,
  alwaysPacks,
  knownPacks,
  packNames,
  packUnits,
  packUnitRefs,
  unitNames,
  isStringList,
  stringListOrEmpty,
  ...
}:
let
  packAssertions = [
    {
      assertion = isStringList packs.always;
      message = "lib/packs: 'always' must be a list of pack names";
    }
    {
      assertion = isStringList packs.known;
      message = "lib/packs: 'known' must be a list of pack names";
    }
    {
      assertion = lib.unique packNames == packNames;
      message = "lib/packs: always/known contain duplicate pack names";
    }
    {
      assertion = lib.filter (pack: builtins.elem pack knownPacks) alwaysPacks == [ ];
      message = "lib/packs: a pack cannot be in both 'always' and 'known'";
    }
    {
      assertion = builtins.isAttrs packs.units;
      message = "lib/packs: 'units' must be an attrset";
    }
    {
      assertion =
        builtins.isAttrs packs.units && lib.all (pack: builtins.elem pack packNames) packUnitRefs;
      message = "lib/packs: units declared for unknown packs: ${
        lib.concatStringsSep ", " (lib.filter (pack: !(builtins.elem pack packNames)) packUnitRefs)
      }";
    }
  ];

  packUnitShape = lib.mapAttrsToList (pack: value: {
    assertion = isStringList value;
    message = "lib/packs: units.${pack} must be a list of unit names";
  }) packUnits;

  packUnitRefsAssertions = lib.concatMap (
    pack:
    lib.map (unit: {
      assertion = builtins.elem unit unitNames;
      message = "pack '${pack}' references unknown unit '${unit}'";
    }) (stringListOrEmpty (packUnits.${pack} or [ ]))
  ) packUnitRefs;
in
packAssertions ++ packUnitShape ++ packUnitRefsAssertions
