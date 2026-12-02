{
  description = "demian's dotfiles for Arch Linux with Home Manager and system-manager";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    system-manager = {
      url = "github:numtide/system-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    luciole.url = "github:noctalia-dev/luciole";

    spotifast = {
      url = "github:crmne/spotifast";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      home-manager,
      system-manager,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      lib = nixpkgs.lib;

      packs = import ./lib/packs;
      packsToCheck = packs.always ++ packs.known;
      expectations = import ./lib/expectations.nix;

      mkHome =
        extraModules:
        home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          extraSpecialArgs = { inherit inputs; };
          modules = [ ./home/demian.nix ] ++ extraModules;
        };

      packCheck =
        name:
        let
          enabledPacks = if builtins.elem name packs.always then [ ] else [ name ];
          cfg = mkHome [ { my.enabledPacks = lib.mkForce enabledPacks; } ];
          failedAssertions = builtins.filter (a: !a.assertion) cfg.config.assertions;
          summary = {
            inherit enabledPacks;
            packages = map (p: lib.getName p) cfg.config.home.packages;
            activeUnits = cfg.config.my.activeUnits;
            activeNixUnits = cfg.config.my.activeNixUnits;
            activePacmanUnits = cfg.config.my.activePacmanUnits;
            activeCapabilities = cfg.config.my.activeCapabilities;
            capabilityProviders = cfg.config.my.capabilityProviders;
            sessionVariables = cfg.config.home.sessionVariables;
          };
        in
        if failedAssertions != [ ] then
          throw (
            "Pack ${name} failed assertions:\n"
            + lib.concatStringsSep "\n" (map (a: a.message) failedAssertions)
          )
        else
          pkgs.writeText "pack-${name}.json" (builtins.toJSON summary);

      mkSystem =
        extraModules:
        system-manager.lib.makeSystemConfig {
          modules = [ ./system/arch.nix ] ++ extraModules;
        };

      systemPackCheck =
        name: enabledPacks: expected:
        let
          cfg = mkSystem [ { my.enabledPacks = lib.mkForce enabledPacks; } ];
          state = cfg.config.my.applyState;

          stateOk = lib.all (
            repo:
            let
              active = lib.hasInfix "\n[${repo}]\n" state.managedEtcText."pacman.conf";
              disabled = lib.hasInfix "\n#[${repo}]\n" state.managedEtcText."pacman.conf";
            in
            if builtins.elem repo state.requiredSystemRepos then active && !disabled else disabled && !active
          ) state.knownSystemRepos;

          managedEtcOk = lib.all (path: state.managedEtcText.${path} != "") state.managedEtc;

          preconditionsOk = lib.all (
            precondition:
            lib.all (needle: lib.hasInfix needle state.managedEtcText.${precondition.etc}) precondition.contains
          ) state.systemPreconditions;

          noUpgradeOk = lib.all (
            path: lib.hasInfix "NoUpgrade = etc/${path}" state.managedEtcText."pacman.conf"
          ) state.managedEtc;

          expectationsOk =
            lib.sort (a: b: a < b) (expected.pacman or [ ]) == lib.sort (a: b: a < b) state.pacmanPackages
            &&
              lib.sort (a: b: a < b) (expected.capabilities or [ ])
              == lib.sort (a: b: a < b) state.activeCapabilities;

          failedAssertions = builtins.filter (a: !a.assertion) cfg.config.assertions;
        in
        if failedAssertions != [ ] then
          throw (
            "system pack check ${name} failed assertions:\n"
            + lib.concatStringsSep "\n" (map (a: a.message) failedAssertions)
          )
        else if !stateOk then
          throw "system pack check ${name}: repository blocks do not match requiredSystemRepos"
        else if !managedEtcOk then
          throw "system pack check ${name}: a managed /etc file has no text content"
        else if !preconditionsOk then
          throw "system pack check ${name}: a system precondition is not satisfied"
        else if !noUpgradeOk then
          throw "system pack check ${name}: pacman.conf is missing a NoUpgrade entry"
        else if !expectationsOk then
          throw "system pack check ${name}: expected packages or capabilities are missing"
        else
          pkgs.writeText "system-pack-${name}.json" (
            builtins.toJSON {
              inherit
                enabledPacks
                expected
                ;
              inherit (state)
                activeUnits
                activeNixUnits
                activePacmanUnits
                activeCapabilities
                capabilityProviders
                pacmanPackages
                requiredSystemRepos
                knownSystemRepos
                managedEtc
                managedEtcText
                systemPreconditions
                requiredPaths
                ;
              pacmanConf = state.managedEtcText."pacman.conf";
            }
          );

      systemChecks = lib.listToAttrs (
        map (name: {
          name = "system-${name}";
          value = systemPackCheck name [ name ] (expectations.${name} or { });
        }) packs.known
      );
    in
    {
      homeConfigurations."demian@arch" = mkHome [ ];

      systemConfigs.arch = mkSystem [ ];

      checks.x86_64-linux =
        lib.listToAttrs (
          map (name: {
            name = "pack-${name}";
            value = packCheck name;
          }) packsToCheck
        )
        // systemChecks
        // {
          system-core = systemPackCheck "core" [ ] { };
          system-games-off = systemPackCheck "games-off" [ ] { };
          architecture = pkgs.writeText "architecture-check.json" (
            builtins.toJSON (import ./lib/selftest.nix { inherit lib; })
          );
        };

      packages.x86_64-linux = {
        home-manager = home-manager.packages.x86_64-linux.home-manager;
        system-manager = system-manager.packages.x86_64-linux.default;
      };

      formatter.x86_64-linux = pkgs.nixfmt;
    };
}
