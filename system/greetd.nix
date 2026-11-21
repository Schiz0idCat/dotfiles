{
  ...
}:
{
  environment.etc."greetd/config.toml".source = ../files/system/greetd/config.toml;

  environment.etc."greetd/start-hyprland" = {
    source = ../files/system/greetd/start-hyprland;
    mode = "0755";
  };
}
