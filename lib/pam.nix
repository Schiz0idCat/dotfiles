{ lib }:
let
  controls = "required|requisite|sufficient|optional|include|substack";

  parse = line: builtins.match "^(${controls})[[:space:]]+([^[:space:]]+)([[:space:]].*)?$" line;

  # A provider supplies the part after the PAM section type, e.g.
  #   optional pam_gnome_keyring.so
  # Section prefixes (auth/account/password/session) are not allowed here.
  validLine =
    line:
    builtins.isString line
    && !(lib.hasInfix "\n" line)
    && !(lib.hasInfix "\r" line)
    && parse line != null;

  # Derive the file that must exist after package installation.
  # Bare module names follow the Arch convention /usr/lib/security/<module>.
  modulePath =
    line:
    let
      match = parse line;
    in
    if match == null then
      null
    else
      let
        module = builtins.elemAt match 1;
      in
      if lib.hasPrefix "/" module then
        module
      else if lib.hasSuffix ".so" module then
        "/usr/lib/security/${module}"
      else
        null;

  modulePaths = lines: lib.filter (path: path != null) (map modulePath lines);
in
{
  inherit
    validLine
    modulePath
    modulePaths
    ;
}
