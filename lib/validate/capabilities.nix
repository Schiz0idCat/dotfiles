{
  lib,
  capabilities,
  capabilityNames,
  unitNames,
  capabilityValue,
  capabilityMeta,
  safeCapabilityRequires,
  safeCapabilityProviders,
  safeProvides,
  isStringList,
  unknownKeys,
  ...
}:
let
  capabilityAssertions = lib.concatMap (
    name:
    let
      capability = capabilityMeta name;
      unknown = unknownKeys [ "requires" "providers" "effects" "internal" "description" ] capability;
    in
    [
      {
        assertion = builtins.isAttrs (capabilityValue name);
        message = "capability '${name}' must return an attrset";
      }
      {
        assertion = unknown == [ ];
        message = "capability '${name}': unknown field(s): ${lib.concatStringsSep ", " unknown}";
      }
      {
        assertion = isStringList (capability.requires or [ ]);
        message = "capability '${name}': 'requires' must be a list of capability names";
      }
      {
        assertion = isStringList (capability.providers or [ ]);
        message = "capability '${name}': 'providers' must be a list of unit names";
      }
      {
        assertion = builtins.isBool (capability.effects or true);
        message = "capability '${name}': 'effects' must be a boolean";
      }
      {
        assertion = builtins.isBool (capability.internal or false);
        message = "capability '${name}': 'internal' must be a boolean";
      }
      {
        assertion = !(capability ? description) || builtins.isString capability.description;
        message = "capability '${name}': 'description' must be a string";
      }
    ]
  ) capabilityNames;

  capabilityReferenceAssertions = lib.concatMap (
    name:
    lib.map (other: {
      assertion = builtins.elem other capabilityNames;
      message = "capability '${name}' requires unknown capability '${other}'";
    }) (safeCapabilityRequires name)
    ++ lib.map (unit: {
      assertion = builtins.elem unit unitNames;
      message = "capability '${name}' lists unknown provider unit '${unit}'";
    }) (safeCapabilityProviders name)
    ++ lib.map (unit: {
      assertion = builtins.elem name (safeProvides unit);
      message = "capability '${name}' lists provider '${unit}' but that unit does not declare it in 'provides'";
    }) (safeCapabilityProviders name)
  ) capabilityNames;
in
capabilityAssertions ++ capabilityReferenceAssertions
