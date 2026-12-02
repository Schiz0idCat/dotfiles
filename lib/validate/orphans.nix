{
  lib,
  orphanUnits,
  orphanCapabilities,
  ...
}:
[
  {
    assertion = orphanUnits == [ ];
    message = "orphan units (not referenced by a pack or capability provider): ${lib.concatStringsSep ", " orphanUnits}";
  }
  {
    assertion = orphanCapabilities == [ ];
    message = "orphan capabilities (not required by a unit or capability): ${lib.concatStringsSep ", " orphanCapabilities}";
  }
]
