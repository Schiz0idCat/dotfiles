{
  config,
  ...
}:
{
  programs.oh-my-posh = {
    enable = true;
    configFile = "${config.my.dotfilesDir}/.config/oh-my-posh/ohmyposhrc.toml";
  };

  xdg.configFile."oh-my-posh/ohmyposhrc.toml".source =
    config.my.dotfile ".config/oh-my-posh/ohmyposhrc.toml";
}
