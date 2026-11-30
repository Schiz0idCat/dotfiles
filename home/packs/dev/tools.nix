{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf config.my.packEnabled.dev {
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
