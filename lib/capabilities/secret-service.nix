{
  # A running Secret Service provider is required for Spotifast to persist
  # its Spotify login and Spotify Soloist key. Providers are selected in order;
  # the first unit that is already active wins, otherwise the first is added.
  providers = [ "gnome-keyring" ];
}
