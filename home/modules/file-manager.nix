{ config, lib, ... }:
{
  config = lib.mkIf config.programs.luciole.enable {
    # Keep the portal config editable in the repo; link Luciole's upstream
    # FileManager1 service so its Exec path stays in sync with the package.
    xdg.mimeApps = {
      enable = true;
      defaultApplications = {
        "inode/directory" = "dev.noctalia.luciole.desktop";
      };
    };

    xdg.configFile."xdg-desktop-portal/hyprland-portals.conf".source =
      config.my.dotfile ".config/xdg-desktop-portal/hyprland-portals.conf";

    xdg.dataFile."dbus-1/services/org.freedesktop.FileManager1.service".source =
      "${config.programs.luciole.package}/share/dbus-1/services/dev.noctalia.luciole.FileManager1.service";
  };
}
