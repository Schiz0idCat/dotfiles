{
  lib,
  capabilityNames,
  unitNames,
  providerEntries,
  effectCapabilities,
  safeCapabilityProviders,
  safeProvides,
  unknownKeys,
  isNonEmptyString,
  isOptionalString,
  ...
}:
let
  providerAssertions = lib.concatMap (
    provider:
    let
      capability = provider.meta.capability or "";
      providerUnit = provider.meta.provider or null;
      capabilityExists = builtins.elem capability capabilityNames;
      unknown = unknownKeys [ "capability" "provider" "description" ] provider.meta;
    in
    [
      {
        assertion = provider.metaOk;
        message = "provider ${provider.scope}/${provider.name}: 'meta' must be an attrset";
      }
      {
        assertion = builtins.isFunction provider.module;
        message = "provider ${provider.scope}/${provider.name}: 'module' must be a function";
      }
      {
        assertion = unknown == [ ];
        message = "provider ${provider.scope}/${provider.name}: unknown field(s): ${lib.concatStringsSep ", " unknown}";
      }
      {
        assertion = isNonEmptyString capability;
        message = "provider ${provider.scope}/${provider.name}: 'meta.capability' must be a non-empty string";
      }
      {
        assertion = capabilityExists;
        message = "provider ${provider.scope}/${provider.name}: unknown capability '${capability}'";
      }
      {
        assertion = isOptionalString providerUnit;
        message = "provider ${provider.scope}/${provider.name}: 'meta.provider' must be null or a unit name";
      }
      {
        assertion = providerUnit == null || builtins.elem providerUnit unitNames;
        message = "provider ${provider.scope}/${provider.name}: unknown provider unit '${providerUnit}'";
      }
      {
        assertion =
          providerUnit == null
          || (capabilityExists && builtins.elem providerUnit (safeCapabilityProviders capability));
        message = "provider ${provider.scope}/${provider.name}: unit '${providerUnit}' is not listed as a provider of '${capability}'";
      }
      {
        assertion =
          providerUnit == null || (capabilityExists && builtins.elem capability (safeProvides providerUnit));
        message = "provider ${provider.scope}/${provider.name}: unit '${providerUnit}' does not declare 'provides = [ \"${capability}\" ]'";
      }
    ]
  ) providerEntries;

  providerCoverage = lib.map (
    capability:
    let
      capabilityProviders = safeCapabilityProviders capability;
      entries = builtins.filter (
        provider: (provider.meta.capability or "") == capability
      ) providerEntries;
      hasGenericProvider = builtins.any (provider: (provider.meta.provider or null) == null) entries;
      coveredProviders = builtins.filter (
        unit: builtins.any (provider: (provider.meta.provider or null) == unit) entries
      ) capabilityProviders;
    in
    {
      assertion =
        if capabilityProviders == [ ] then
          entries != [ ]
        else
          hasGenericProvider || coveredProviders == capabilityProviders;
      message = "capability '${capability}' requires effects but has no provider module for every selected provider";
    }
  ) effectCapabilities;
in
providerAssertions ++ providerCoverage
