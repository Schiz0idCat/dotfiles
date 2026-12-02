{ config, lib, ... }:
let
  requiredRepos = config.my.requiredSystemRepos;

  etcDir = ../etc;
  etcEntries = builtins.readDir etcDir;
  repoNames = lib.filter (name: builtins.match "pacman\\.conf\\.[^.]+" name != null) (
    builtins.attrNames etcEntries
  );

  repoName = name: builtins.head (builtins.match "pacman\\.conf\\.([^.]+)" name);

  repoBlocks = lib.listToAttrs (
    map (
      name:
      let
        repo = repoName name;
        activePath = etcDir + "/pacman.conf.${repo}";
        disabledPath = etcDir + "/pacman.conf.${repo}.disabled";
      in
      {
        name = repo;
        value = {
          active = if builtins.pathExists activePath then builtins.readFile activePath else "";
          disabled = if builtins.pathExists disabledPath then builtins.readFile disabledPath else "";
        };
      }
    ) repoNames
  );

  knownRepos = builtins.attrNames repoBlocks;
  unknownRepos = lib.subtractLists knownRepos requiredRepos;
  missingFragments = lib.filter (
    repo:
    !(builtins.pathExists (etcDir + "/pacman.conf.${repo}"))
    || !(builtins.pathExists (etcDir + "/pacman.conf.${repo}.disabled"))
  ) knownRepos;

  renderedRepos = lib.concatMapStrings (
    repo:
    let
      block = repoBlocks.${repo};
    in
    if builtins.elem repo requiredRepos then block.active else block.disabled
  ) knownRepos;

  noUpgradeLines = lib.concatMapStrings (path: "NoUpgrade = etc/${path}\n") (
    lib.sort (a: b: a < b) config.my.managedEtc
  );

  base = builtins.readFile ../etc/pacman.conf;

  text =
    if unknownRepos != [ ] then
      throw "system/pacman.nix: unsupported system repositories: ${lib.concatStringsSep ", " unknownRepos}"
    else if missingFragments != [ ] then
      throw "system/pacman.nix: missing disabled fragments for: ${lib.concatStringsSep ", " missingFragments}"
    else
      lib.replaceStrings
        [
          "# @@NO_UPGRADE@@\n"
          "# @@SYSTEM_REPOS@@\n"
        ]
        [
          noUpgradeLines
          renderedRepos
        ]
        base;
in
{
  options.my.knownSystemRepos = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    internal = true;
    description = "System repositories supported by the pacman.conf generator";
  };

  config = {
    assertions = [
      {
        assertion = lib.hasInfix "# @@NO_UPGRADE@@\n" base;
        message = "etc/pacman.conf: missing @@NO_UPGRADE@@ marker";
      }
      {
        assertion = lib.hasInfix "# @@SYSTEM_REPOS@@\n" base;
        message = "etc/pacman.conf: missing @@SYSTEM_REPOS@@ marker";
      }
    ];

    my.knownSystemRepos = knownRepos;
    my.managedEtc = [ "pacman.conf" ];

    environment.etc."pacman.conf" = {
      inherit text;
      mode = "symlink";
      replaceExisting = true;
    };
  };
}
