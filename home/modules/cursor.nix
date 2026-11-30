{
  pkgs,
  ...
}:
{
  home.pointerCursor = {
    enable = true;
    name = "capitaine-cursors";
    package = pkgs.capitaine-cursors;
    size = 42;
    gtk.enable = true;
    x11.enable = true;
  };
}
