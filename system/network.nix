{
  ...
}:
{
  environment.etc."NetworkManager/conf.d/10-iwd.conf".source =
    ../etc/NetworkManager/conf.d/10-iwd.conf;

  # systemd-networkd configuration for Ethernet, Wi-Fi, and WWAN.
  # iwd handles Wi-Fi authentication; networkd provides DHCP.
  # replaceExisting lets the switch take over files that already exist in /etc.
  environment.etc."systemd/network/20-ethernet.network" = {
    source = ../etc/systemd/network/20-ethernet.network;
    replaceExisting = true;
  };
  environment.etc."systemd/network/20-wlan.network" = {
    source = ../etc/systemd/network/20-wlan.network;
    replaceExisting = true;
  };
  environment.etc."systemd/network/20-wwan.network" = {
    source = ../etc/systemd/network/20-wwan.network;
    replaceExisting = true;
  };
}
