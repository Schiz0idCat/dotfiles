{ config, lib, ... }:
{
  home.activation.removeBashFiles = lib.hm.dag.entryAfter [ "writeBoundary" ] (
    lib.escapeShellArg "${config.my.dotfilesDir}/.local/bin/cleanup-bash-files"
  );
}
