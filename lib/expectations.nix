# Expected values used by integration checks. Not part of the production graph.
{
  daily = {
    pacman = [ "gnome-keyring" ];
    capabilities = [ "secret-service" ];
  };
  games = {
    pacman = [ "steam" ];
    capabilities = [ "multilib" ];
  };
  university = {
    pacman = [ "zotero" ];
  };
}
