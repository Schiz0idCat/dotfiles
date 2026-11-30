{
  lib,
  packs,
  activePacks,
}:
lib.unique (lib.concatMap (pack: packs.systemRepos.${pack} or [ ]) activePacks)
