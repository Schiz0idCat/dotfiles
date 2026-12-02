let
  registry = import ../registry.nix;
in
{
  nix = registry { dir = ./nix; };
  pacman = registry { dir = ./pacman; };
}
