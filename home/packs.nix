{ config, lib, ... }:
let
  packs = import ../lib/packs.nix;

  packNames = [ "core" ] ++ packs.known;
  activePacks = [ "core" ] ++ config.my.enabledPacks;

  descriptorType = lib.types.submodule {
    options = {
      manager = lib.mkOption {
        type = lib.types.enum [
          "nix"
          "pacman"
        ];
      };

      package = lib.mkOption {
        type = lib.types.either lib.types.package lib.types.str;
        description = "Nix derivation for `nix`; package name for `pacman`";
      };
    };
  };

  descriptors = lib.concatMap (pack: config.my.packPackages.${pack}) activePacks;

  packagesFor = manager: map (p: p.package) (lib.filter (p: p.manager == manager) descriptors);

  allDescriptors = lib.concatLists (lib.attrValues config.my.packPackages);
in
{
  options.my.enabledPacks = lib.mkOption {
    type = lib.types.listOf (lib.types.enum packs.known);
    default = [ ];
    apply = lib.unique;
    description = "Active user packs in addition to core";
  };

  options.my.packEnabled = lib.mkOption {
    type = lib.types.submodule {
      options = lib.genAttrs packNames (
        _:
        lib.mkOption {
          type = lib.types.bool;
          default = false;
        }
      );
    };
    default = { };
    internal = true;
    description = "Derived active state for each pack";
  };

  # Explicit manager/package descriptors. Nix-only packages can use home.packages.
  options.my.packPackages = lib.mkOption {
    type = lib.types.submodule {
      options = lib.genAttrs packNames (
        _:
        lib.mkOption {
          type = lib.types.listOf descriptorType;
          default = [ ];
        }
      );
    };
    default = { };
    internal = true;
    description = "Package descriptors declared by each pack";
  };

  options.my.pacmanPackageNames = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    internal = true;
    description = "Derived pacman package names for packs-sync.sh";
  };

  config = {
    my.packEnabled = lib.genAttrs packNames (pack: builtins.elem pack activePacks);

    my.pacmanPackageNames = lib.unique (packagesFor "pacman");
    home.packages = lib.unique (packagesFor "nix");

    assertions =
      lib.mapAttrsToList (pack: packDescriptors: {
        assertion = packDescriptors == [ ] || builtins.elem pack activePacks;
        message = "my.packPackages.${pack}: descriptors defined for an inactive pack";
      }) config.my.packPackages
      ++ lib.concatLists (
        lib.mapAttrsToList (
          pack: packDescriptors:
          lib.imap0 (index: p: {
            assertion = (p.manager == "nix") == lib.isDerivation p.package;
            message =
              let
                expected = if p.manager == "nix" then "a Nix derivation" else "a package name string";
              in
              "my.packPackages.${pack}[${toString index}]: manager \"${p.manager}\" requires ${expected}";
          }) packDescriptors
        ) config.my.packPackages
      );
  };
}
