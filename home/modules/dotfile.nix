{
  config,
  lib,
  ...
}:
{
  options.my.dotfilesDir = lib.mkOption {
    type = lib.types.str;
    default = "${config.home.homeDirectory}/dotfiles";
    description = "Absolute path to the dotfiles repo";
  };

  options.my.dotfile = lib.mkOption {
    type = lib.types.raw;
    default =
      path:
      config.lib.file.mkOutOfStoreSymlink "${config.my.dotfilesDir}/${path}";
    description = "Creates a direct symlink to a file or directory in the repo";
  };
}
