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
      knownPacks = (import ./lib/packs.nix).known;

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
          enabledPacks = if name == "core" then [ ] else [ name ];
          cfg = mkHome [ { my.enabledPacks = lib.mkForce enabledPacks; } ];
          failedAssertions = builtins.filter (a: !a.assertion) cfg.config.assertions;
          summary = {
            inherit enabledPacks;
            packages = map (p: lib.getName p) cfg.config.home.packages;
            pacman = cfg.config.my.pacmanPackageNames;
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
        name: enabledPacks:
        let
          cfg = mkSystem [ { my.enabledPacks = lib.mkForce enabledPacks; } ];
          pacmanConf = cfg.config.environment.etc."pacman.conf".text;
          knownRepos = cfg.config.my.knownSystemRepos;
          requiredRepos = cfg.config.my.requiredSystemRepos;
          stateOk = lib.all (
            repo:
            let
              active = lib.hasInfix "\n[${repo}]\n" pacmanConf;
              disabled = lib.hasInfix "\n#[${repo}]\n" pacmanConf;
            in
            if builtins.elem repo requiredRepos then active && !disabled else disabled && !active
          ) knownRepos;
        in
        if stateOk then
          pkgs.writeText "system-pack-${name}.json" (
            builtins.toJSON {
              inherit enabledPacks knownRepos requiredRepos;
              pacmanConf = pacmanConf;
            }
          )
        else
          throw "system pack check ${name}: repository blocks do not match requiredSystemRepos";
    in
    {
      homeConfigurations."demian@arch" = mkHome [ ];

      systemConfigs.arch = mkSystem [ ];

      checks.x86_64-linux =
        lib.listToAttrs (
          map (name: {
            name = "pack-${name}";
            value = packCheck name;
          }) ([ "core" ] ++ knownPacks)
        )
        // {
          system-games-on = systemPackCheck "games-on" [ "games" ];
          system-games-off = systemPackCheck "games-off" [ ];
        };

      packages.x86_64-linux = {
        home-manager = home-manager.packages.x86_64-linux.home-manager;
        system-manager = system-manager.packages.x86_64-linux.default;
      };

      formatter.x86_64-linux = pkgs.nixfmt;
    };
}
