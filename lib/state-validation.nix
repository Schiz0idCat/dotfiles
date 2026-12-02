# Pure path validation shared by apply-state and its tests.
{ lib }:
let
  hasControl =
    value:
    lib.any (char: lib.hasInfix char value) [
      "\n"
      "\r"
      "\t"
    ];
in
{
  validManagedPath =
    path:
    builtins.isString path
    && path != ""
    && !(lib.hasPrefix "/" path)
    && !(lib.hasInfix ".." path)
    && !(hasControl path);

  validRequiredPath =
    path:
    builtins.isString path && lib.hasPrefix "/" path && !(lib.hasInfix ".." path) && !(hasControl path);
}
