{
  config,
  lib,
  ...
}:
{
  options.my.dotfilesDir = lib.mkOption {
    type = lib.types.str;
    default = "${config.home.homeDirectory}/dotfiles";
    description = "Ruta absoluta del repo de dotfiles";
  };

  options.my.dotfile = lib.mkOption {
    type = lib.types.raw;
    default =
      path:
      config.lib.file.mkOutOfStoreSymlink "${config.my.dotfilesDir}/${path}";
    description = "Crea un symlink directo a un archivo o directorio del repo";
  };
}
