{
  ...
}:
{
  environment.etc."greetd/config.toml".source = ../etc/greetd/config.toml;

  environment.etc."greetd/start-hyprland" = {
    source = ../etc/greetd/start-hyprland;
    mode = "0755";
  };
}
