# Shared option types used by system modules and validation.
{ lib }:
{
  precondition = lib.types.submodule {
    options = {
      etc = lib.mkOption {
        type = lib.types.str;
        description = "Managed /etc path to inspect, without the /etc/ prefix";
      };
      contains = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Exact single-line strings that must be present";
      };
      description = lib.mkOption {
        type = lib.types.str;
        default = "system precondition";
        description = "Human-readable precondition description";
      };
    };
  };
}
