{ config, lib, ... }:
let
  requiredRepos = config.my.requiredSystemRepos;

  repoBlocks = {
    multilib = {
      active = builtins.readFile ../etc/pacman.conf.multilib;
      disabled = builtins.readFile ../etc/pacman.conf.multilib.disabled;
    };
  };

  knownRepos = builtins.attrNames repoBlocks;
  unknownRepos = lib.subtractLists knownRepos requiredRepos;

  renderedRepos = lib.concatMapStrings (
    repo:
    let
      block = repoBlocks.${repo};
    in
    if builtins.elem repo requiredRepos then block.active else block.disabled
  ) knownRepos;

  base = builtins.readFile ../etc/pacman.conf;

  text =
    if unknownRepos != [ ] then
      throw "system/pacman.nix: unsupported system repositories: ${lib.concatStringsSep ", " unknownRepos}"
    else
      lib.replaceStrings [ "# @@SYSTEM_REPOS@@\n" ] [ renderedRepos ] base;
in
{
  options.my.knownSystemRepos = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    internal = true;
    description = "System repositories supported by the pacman.conf generator";
  };

  config = {
    my.knownSystemRepos = knownRepos;
    environment.etc."pacman.conf" = {
      inherit text;
      mode = "symlink";
      replaceExisting = true;
    };
  };
}
