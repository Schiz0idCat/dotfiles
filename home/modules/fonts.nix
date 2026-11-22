{
  config,
  pkgs,
  ...
}:
{
  fonts.fontconfig.enable = true;

  home.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.arimo
    open-sans
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
  ];

  # Solo se enlaza el fragmento propio; Home Manager genera fonts.conf y conf.d.
  xdg.configFile."fontconfig/conf.d/50-user.conf".source =
    config.my.dotfile ".config/fontconfig/conf.d/50-user.conf";
}
