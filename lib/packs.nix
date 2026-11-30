{
  # Valid user packs. `core` is not listed because it is always imported.
  known = [
    "daily"
    "dev"
    "games"
    "hacking"
    "university"
    "work"
  ];

  # System repositories required by each pack. system-manager uses this to
  # enable or comment the corresponding block in /etc/pacman.conf.
  systemRepos = {
    games = [ "multilib" ];
  };
}
