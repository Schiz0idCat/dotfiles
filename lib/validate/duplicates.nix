{
  lib,
  duplicatedUnits,
  duplicatedPacmanPackages,
  ...
}:
[
  {
    assertion = duplicatedUnits == [ ];
    message = "units declared in both lib/units/nix and lib/units/pacman: ${lib.concatStringsSep ", " duplicatedUnits}";
  }
  {
    assertion = duplicatedPacmanPackages == [ ];
    message = "lib/units/pacman declares duplicate package names: ${lib.concatStringsSep ", " duplicatedPacmanPackages}";
  }
]
