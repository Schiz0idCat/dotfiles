{
  ...
}:
{
  environment.etc."NetworkManager/conf.d/10-iwd.conf".text = ''
    [device]
    wifi.backend=iwd
  '';
}
