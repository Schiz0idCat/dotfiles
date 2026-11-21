{
  ...
}:
{
  # Configuración del escritorio. Los binarios de Hyprland/Waybar/Wofi
  # siguen en pacman por su acoplamiento al sistema.
  xdg.configFile."hypr".source = ../../hypr;
  xdg.configFile."waybar".source = ../../waybar;
  xdg.configFile."wofi".source = ../../wofi;

  xdg.dataFile."wallpapers".source = ../../images/backgrounds;
  xdg.dataFile."profile".source = ../../images/profile;
}
