# Machine-readable state consumed by bootstrap scripts.
# This is the single JSON API between Nix and shell tooling.
{ config, lib, ... }:
let
  types = import ../lib/types.nix { inherit lib; };
  stateValidation = import ../lib/state-validation.nix { inherit lib; };

  etcText =
    path:
    let
      file = config.environment.etc.${path} or { };
      text = file.text or null;
    in
    if builtins.isString text then text else "";

  managedText = lib.genAttrs config.my.managedEtc etcText;

  inherit (stateValidation) validManagedPath validRequiredPath;
in
{
  options.my.applyState = lib.mkOption {
    type = lib.types.submodule {
      options = {
        activeUnits = lib.mkOption { type = lib.types.listOf lib.types.str; };
        activeNixUnits = lib.mkOption { type = lib.types.listOf lib.types.str; };
        activePacmanUnits = lib.mkOption { type = lib.types.listOf lib.types.str; };
        activeCapabilities = lib.mkOption { type = lib.types.listOf lib.types.str; };
        capabilityProviders = lib.mkOption {
          type = lib.types.attrsOf (lib.types.nullOr lib.types.str);
        };
        pacmanPackages = lib.mkOption { type = lib.types.listOf lib.types.str; };
        requiredSystemRepos = lib.mkOption { type = lib.types.listOf lib.types.str; };
        knownSystemRepos = lib.mkOption { type = lib.types.listOf lib.types.str; };
        managedEtc = lib.mkOption { type = lib.types.listOf lib.types.str; };
        managedEtcText = lib.mkOption { type = lib.types.attrsOf lib.types.str; };
        systemPreconditions = lib.mkOption { type = lib.types.listOf types.precondition; };
        requiredPaths = lib.mkOption { type = lib.types.listOf lib.types.str; };
        pamEtc = lib.mkOption { type = lib.types.str; };
      };
    };
    internal = true;
    readOnly = true;
    description = "Machine-readable state consumed by bootstrap scripts";
  };

  config = {
    assertions = [
      {
        assertion = lib.all validManagedPath config.my.managedEtc;
        message = "my.managedEtc entries must be relative /etc paths without '..'";
      }
      {
        assertion = builtins.elem config.my.pam.etc config.my.managedEtc;
        message = "my.pam.etc must be listed in my.managedEtc";
      }
      {
        assertion = validManagedPath config.my.pam.etc;
        message = "my.pam.etc must be a relative path without control characters";
      }
      {
        assertion = lib.all (
          precondition: builtins.elem precondition.etc config.my.managedEtc
        ) config.my.systemPreconditions;
        message = "a system precondition references a path that is not in my.managedEtc";
      }
      {
        assertion = lib.all (
          precondition:
          lib.all (
            line: builtins.isString line && !(lib.hasInfix "\n" line) && !(lib.hasInfix "\r" line)
          ) precondition.contains
        ) config.my.systemPreconditions;
        message = "system preconditions must contain single-line strings";
      }
      {
        assertion = lib.all (path: managedText.${path} != "") config.my.managedEtc;
        message = "a managed /etc file has no text content";
      }
      {
        assertion = lib.all validRequiredPath config.my.requiredPaths;
        message = "my.requiredPaths entries must be absolute paths without '..' or control characters";
      }
    ];

    my.applyState = {
      activeUnits = config.my.activeUnits;
      activeNixUnits = config.my.activeNixUnits;
      activePacmanUnits = config.my.activePacmanUnits;
      activeCapabilities = config.my.activeCapabilities;
      capabilityProviders = config.my.capabilityProviders;
      pacmanPackages = config.my.pacmanPackages;
      requiredSystemRepos = config.my.requiredSystemRepos;
      knownSystemRepos = config.my.knownSystemRepos;
      managedEtc = config.my.managedEtc;
      managedEtcText = managedText;
      systemPreconditions = config.my.systemPreconditions;
      requiredPaths = config.my.requiredPaths;
      pamEtc = config.my.pam.etc;
    };
  };
}
