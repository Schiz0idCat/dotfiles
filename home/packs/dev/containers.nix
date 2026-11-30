{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf config.my.packEnabled.dev {
    home.packages = with pkgs; [
      docker-client
      docker-buildx
      docker-compose
    ];
  };
}
