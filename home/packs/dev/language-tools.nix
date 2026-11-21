{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf (builtins.elem "dev" config.my.enabledPacks) {
    home.packages = with pkgs; [
      # C / C++
      gcc
      clang
      llvm
      cmake

      # Python
      python3
      uv

      # Otros lenguajes
      go
      rustc
      cargo
      nodejs
      jdk

      # LaTeX mínimo. Las colecciones opcionales se agregan cuando hagan falta.
      texlive.combined.scheme-basic
      biber

      # Cross-compile: descomentar cuando se use.
      # mingw-w64-gcc
    ];
  };
}
