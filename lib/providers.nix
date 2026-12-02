# All provider registries, used by validation and by the evaluator modules.
{
  system = import ./registry.nix { dir = ../system/providers; };
  home = import ./registry.nix { dir = ../home/providers; };
}
