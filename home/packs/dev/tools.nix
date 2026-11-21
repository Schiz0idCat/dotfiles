{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf (builtins.elem "dev" config.my.enabledPacks) {
    home.packages = with pkgs; [
      git
      git-filter-repo
      lazygit
      gh
      dbeaver-bin
      vscode
      opencode
      openssh
    ];
  };
}
