{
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

  # Se instala como conf.d para no pisar el fonts.conf que genera Home Manager.
  xdg.configFile."fontconfig/conf.d/50-user.conf".source = ../../fontconfig/fonts.conf;
}
