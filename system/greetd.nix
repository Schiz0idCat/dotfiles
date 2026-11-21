{
  ...
}:
{
  environment.etc."greetd/config.toml".source = ./files/greetd/config.toml;

  environment.etc."greetd/start-hyprland" = {
    source = ./files/greetd/start-hyprland;
    mode = "0755";
  };
}
