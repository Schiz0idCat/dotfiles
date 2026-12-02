import ../../lib/provider.nix {
  capability = "multilib";
  description = "Enable the multilib pacman repository";
  effects = { lib, ... }: {
    my.requiredSystemRepos = [ "multilib" ];
  };
}
