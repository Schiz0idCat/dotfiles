let
  providerRegistry = import ../../lib/registry.nix { dir = ./.; };
in
{
  imports = map (provider: provider.module) (builtins.attrValues providerRegistry);
}
