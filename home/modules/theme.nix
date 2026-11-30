{ pkgs, ... }:
{
  # colorScheme drives GTK4/libadwaita/portal; theme pins GTK3/Electron.
  gtk = {
    enable = true;
    colorScheme = "dark";
    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };
    iconTheme = {
      name = "Adwaita";
      package = pkgs.adwaita-icon-theme;
    };
    font = {
      name = "Adwaita Sans";
      size = 11;
      package = pkgs.adwaita-fonts;
    };
  };

  # Qt6 apps (OBS, qBittorrent, Anki) use the GTK3 platform theme.
  qt = {
    enable = true;
    platformTheme.name = "gtk3";
  };
}
