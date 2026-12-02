# Load every regular *.nix file in `dir` as `name = import file`.
# `default.nix` is reserved for the directory module itself.
{ dir }:
let
  entries = builtins.readDir dir;
  names = builtins.attrNames entries;
  files = builtins.filter (
    name:
    entries.${name} == "regular" && name != "default.nix" && builtins.match ".*\\.nix" name != null
  ) names;
in
builtins.listToAttrs (
  map (file: {
    name = builtins.head (builtins.match "(.*)\\.nix" file);
    value = import (dir + "/${file}");
  }) files
)
