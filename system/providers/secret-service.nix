import ../../lib/provider.nix {
  capability = "secret-service";
  provider = "gnome-keyring";
  description = "Enable GNOME Keyring PAM integration";
  effects = { lib, ... }: {
    my.pam = {
      auth = [ "optional pam_gnome_keyring.so" ];
      session = [ "optional pam_gnome_keyring.so auto_start" ];
      password = [ "optional pam_gnome_keyring.so" ];
    };
  };
}
