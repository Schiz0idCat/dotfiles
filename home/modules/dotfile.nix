{
  config,
  lib,
  ...
}:
{
  options.my.dotfile = lib.mkOption {
    type = lib.types.raw;
    default =
      path:
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/${path}";
    description = "Crea un symlink directo al archivo o directorio dentro de ~/dotfiles";
  };
}
