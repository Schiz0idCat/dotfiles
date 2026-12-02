{
  lib,
  units,
  unitNames,
  capabilityNames,
  unitValue,
  unitMeta,
  safeRequires,
  safeProvides,
  safeCapabilityProviders,
  isStringList,
  isNonEmptyString,
  unknownKeys,
  ...
}:
let
  unitAssertions = lib.concatMap (
    name:
    let
      unit = unitMeta name;
      isNix = builtins.hasAttr name units.nix;
      allowed =
        if isNix then
          [
            "build"
            "requires"
            "provides"
            "internal"
            "description"
          ]
        else
          [
            "package"
            "requires"
            "provides"
            "internal"
            "description"
          ];
      unknown = unknownKeys allowed unit;
      requires = unit.requires or [ ];
      provides = unit.provides or [ ];
    in
    [
      {
        assertion = builtins.isAttrs (unitValue name);
        message = "unit '${name}' must return an attrset";
      }
      {
        assertion = unknown == [ ];
        message = "unit '${name}': unknown field(s): ${lib.concatStringsSep ", " unknown}";
      }
      {
        assertion = isStringList requires;
        message = "unit '${name}': 'requires' must be a list of capability names";
      }
      {
        assertion = isStringList provides;
        message = "unit '${name}': 'provides' must be a list of capability names";
      }
      {
        assertion = builtins.isBool (unit.internal or false);
        message = "unit '${name}': 'internal' must be a boolean";
      }
      {
        assertion = !(unit ? description) || builtins.isString unit.description;
        message = "unit '${name}': 'description' must be a string";
      }
    ]
    ++ (
      if isNix then
        [
          {
            assertion = unit ? build && builtins.isFunction unit.build;
            message = "lib/units/nix/${name}.nix: 'build' must be a function";
          }
        ]
      else
        [
          {
            assertion = unit ? package && isNonEmptyString unit.package;
            message = "lib/units/pacman/${name}.nix: 'package' must be a non-empty string";
          }
        ]
    )
  ) unitNames;

  unitReferenceAssertions = lib.concatMap (
    name:
    lib.map (capability: {
      assertion = builtins.elem capability capabilityNames;
      message = "unit '${name}' requires unknown capability '${capability}'";
    }) (safeRequires name)
    ++ lib.map (capability: {
      assertion = builtins.elem capability capabilityNames;
      message = "unit '${name}' provides unknown capability '${capability}'";
    }) (safeProvides name)
    ++ lib.map (capability: {
      assertion = builtins.elem name (safeCapabilityProviders capability);
      message = "unit '${name}' provides '${capability}' but the capability does not list it as a provider";
    }) (safeProvides name)
  ) unitNames;
in
unitAssertions ++ unitReferenceAssertions
