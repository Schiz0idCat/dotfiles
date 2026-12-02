# Contract for a capability provider.
#
# A provider contributes effects for one capability. When `provider` is set,
# the effects apply only if that unit was selected as the capability provider.
{
  capability,
  provider ? null,
  description ? null,
  effects,
}:
{
  meta = {
    inherit
      capability
      provider
      description
      ;
  };

  module =
    { config, lib, ... }:
    let
      active = lib.elem capability config.my.activeCapabilities;
      selected = provider == null || (config.my.capabilityProviders.${capability} or null) == provider;
    in
    {
      config = lib.mkIf (active && selected) (effects {
        inherit config lib;
      });
    };
}
