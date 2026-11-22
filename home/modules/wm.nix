{
  config,
  ...
}:
{
  xdg.configFile."hypr".source = config.my.dotfile ".config/hypr";
  xdg.configFile."waybar".source = config.my.dotfile ".config/waybar";
  xdg.configFile."wofi".source = config.my.dotfile ".config/wofi";

  xdg.dataFile."wallpapers".source = config.my.dotfile ".local/share/wallpapers";
  xdg.dataFile."profile".source = config.my.dotfile ".local/share/profile";
}
