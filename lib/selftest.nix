# Small pure tests for the resolver and validation contracts.
{ lib }:
let
  basePacks = {
    always = [ "core" ];
    known = [ "test" ];
    units = {
      test = [ "app" ];
    };
  };

  baseUnits = {
    nix = {
      app = {
        requires = [ "db" ];
        build = _: null;
      };
    };
    pacman = {
      db-a = {
        package = "db-a";
        provides = [ "db" ];
      };
      db-b = {
        package = "db-b";
        provides = [ "db" ];
      };
    };
  };

  baseCapabilities = {
    db = {
      providers = [
        "db-a"
        "db-b"
      ];
      effects = false;
    };
  };

  resolve =
    packs: units: capabilities:
    import ./resolver.nix {
      inherit
        lib
        packs
        units
        capabilities
        ;
      activePacks = packs.always ++ [ "test" ];
    };

  providerSelection = resolve basePacks baseUnits baseCapabilities;

  activeProvider = resolve (
    basePacks
    // {
      units.test = [
        "app"
        "db-b"
      ];
    }
  ) baseUnits baseCapabilities;

  capabilityChain =
    resolve basePacks
      {
        nix = {
          app = {
            requires = [ "cap-a" ];
            build = _: null;
          };
        };
        pacman = {
          impl-b = {
            package = "impl-b";
            provides = [ "cap-b" ];
          };
        };
      }
      {
        cap-a = {
          requires = [ "cap-b" ];
          effects = false;
        };
        cap-b = {
          providers = [ "impl-b" ];
          effects = false;
        };
      };

  invalidUnits = {
    nix = {
      app = {
        require = [ "db" ];
        build = _: null;
      };
    };
    pacman = baseUnits.pacman;
  };

  validation = import ./validate {
    inherit lib;
    packs = basePacks;
    units = invalidUnits;
    capabilities = baseCapabilities;
    providers = {
      system = { };
      home = { };
    };
  };

  invalidMessages = map (assertion: assertion.message) (
    builtins.filter (assertion: !assertion.assertion) validation
  );

  corePacks = basePacks // {
    units = basePacks.units // {
      core = [ "db-a" ];
    };
  };

  coreValidation = import ./validate {
    inherit lib;
    packs = corePacks;
    units = baseUnits;
    capabilities = baseCapabilities;
    providers = {
      system = { };
      home = { };
    };
  };

  coreFailures = map (assertion: assertion.message) (
    builtins.filter (assertion: !assertion.assertion) coreValidation
  );

  badProviderValidation = import ./validate {
    inherit lib;
    packs = basePacks;
    units = baseUnits;
    capabilities = baseCapabilities;
    providers = {
      system = {
        bad = {
          meta = {
            capability = "nope";
          };
          module = _: { };
        };
      };
      home = { };
    };
  };

  badProviderMessages = map (assertion: assertion.message) (
    builtins.filter (assertion: !assertion.assertion) badProviderValidation
  );

  altCapabilities = {
    db = {
      providers = [
        "db-a"
        "db-b"
      ];
    };
  };

  altProviderValidation = import ./validate {
    inherit lib;
    packs = basePacks;
    units = baseUnits;
    capabilities = altCapabilities;
    providers = {
      system = {
        db-a = {
          meta = {
            capability = "db";
            provider = "db-a";
          };
          module = _: { };
        };
      };
      home = { };
    };
  };

  altProviderMessages = map (assertion: assertion.message) (
    builtins.filter (assertion: !assertion.assertion) altProviderValidation
  );

  cycle =
    resolve basePacks
      {
        nix = {
          app = {
            requires = [ "cap-a" ];
            build = _: null;
          };
        };
        pacman = { };
      }
      {
        cap-a = {
          requires = [ "cap-b" ];
          effects = false;
        };
        cap-b = {
          requires = [ "cap-a" ];
          effects = false;
        };
      };

  pam = import ./pam.nix { inherit lib; };
  stateValidation = import ./state-validation.nix { inherit lib; };

  badUnitUnits = {
    nix = {
      app = "not-an-attrset";
    };
    pacman = baseUnits.pacman;
  };

  badUnitValidation = import ./validate {
    inherit lib;
    packs = basePacks;
    units = badUnitUnits;
    capabilities = baseCapabilities;
    providers = {
      system = { };
      home = { };
    };
  };

  badUnitMessages = map (assertion: assertion.message) (
    builtins.filter (assertion: !assertion.assertion) badUnitValidation
  );
in
assert providerSelection.providerSelections.db == "db-a";
assert builtins.elem "db-a" providerSelection.units;
assert activeProvider.providerSelections.db == "db-b";
assert builtins.elem "db-b" activeProvider.units;
assert
  capabilityChain.capabilities == [
    "cap-a"
    "cap-b"
  ];
assert builtins.elem "impl-b" capabilityChain.units;
assert builtins.any (message: lib.hasInfix "unknown field" message) invalidMessages;
assert coreFailures == [ ];
assert builtins.any (message: lib.hasInfix "unknown capability 'nope'" message) badProviderMessages;
assert builtins.any (
  message: lib.hasInfix "no provider module for every selected provider" message
) altProviderMessages;
assert
  cycle.capabilities == [
    "cap-a"
    "cap-b"
  ];
assert cycle.units == [ "app" ];
assert pam.validLine "optional pam_gnome_keyring.so";
assert pam.validLine "optional pam_gnome_keyring.so auto_start";
assert !(pam.validLine "auth optional pam_gnome_keyring.so");
assert !(pam.validLine "");
assert !(pam.validLine "optional");
assert pam.modulePath "optional pam_gnome_keyring.so" == "/usr/lib/security/pam_gnome_keyring.so";
assert pam.modulePath "optional /custom/pam_foo.so" == "/custom/pam_foo.so";
assert pam.modulePath "include system-local-login" == null;
assert
  pam.modulePaths [
    "optional pam_a.so"
    "include local"
  ] == [ "/usr/lib/security/pam_a.so" ];
assert stateValidation.validManagedPath "pam.d/greetd";
assert !(stateValidation.validManagedPath "/pam.d/greetd");
assert !(stateValidation.validManagedPath "pam.d/../greetd");
assert !(stateValidation.validManagedPath "pam.d/greetd\t");
assert stateValidation.validRequiredPath "/usr/lib/security/pam_gnome_keyring.so";
assert !(stateValidation.validRequiredPath "relative/path");
assert !(stateValidation.validRequiredPath "/usr/../pam.so");
assert builtins.any (message: lib.hasInfix "must return an attrset" message) badUnitMessages;
{
  inherit
    providerSelection
    activeProvider
    capabilityChain
    invalidMessages
    coreFailures
    badProviderMessages
    altProviderMessages
    cycle
    badUnitMessages
    ;
}
