{
  config,
  ...
}:
{
  xdg.configFile."kitty".source = config.my.dotfile ".config/kitty";
  xdg.configFile."mpv".source = config.my.dotfile ".config/mpv";
  xdg.configFile."nvim".source = config.my.dotfile ".config/nvim";
}
