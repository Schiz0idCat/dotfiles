{
  ...
}:
{
  environment.etc."NetworkManager/conf.d/10-iwd.conf".source =
    ../etc/NetworkManager/conf.d/10-iwd.conf;

  # Configuración de systemd-networkd para Ethernet, Wi-Fi y WWAN.
  # iwd se encarga de la autenticación Wi-Fi; networkd entrega DHCP.
  # replaceExisting permite tomar los archivos que ya existan en /etc.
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
