{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf (builtins.elem "dev" config.my.enabledPacks) {
    # Solo cliente/plugins. El daemon se maneja fuera de Nix:
    # Docker rootless como servicio de usuario, o `dockerd` manual.
    home.packages = with pkgs; [
      docker-client
      docker-buildx
      docker-compose
    ];
  };
}
