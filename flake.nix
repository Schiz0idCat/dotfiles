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
    in
    {
      homeConfigurations."demian@arch" = home-manager.lib.homeManagerConfiguration {
        pkgs = nixpkgs.legacyPackages.${system};
        extraSpecialArgs = { inherit inputs; };
        modules = [ ./home/demian.nix ];
      };

      systemConfigs.arch = system-manager.lib.makeSystemConfig {
        modules = [ ./system/arch.nix ];
      };

      packages.x86_64-linux = {
        home-manager = home-manager.packages.x86_64-linux.home-manager;
        system-manager = system-manager.packages.x86_64-linux.default;
      };

      formatter.x86_64-linux = nixpkgs.legacyPackages.${system}.nixfmt;
    };
}
