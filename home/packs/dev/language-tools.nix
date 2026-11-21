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

      # LaTeX mínimo con soporte de español.
      (texlive.combine {
        inherit (texlive) scheme-basic latex latexrecommended collection-langspanish;
      })
      biber

      # Cross-compile: descomentar cuando se use.
      # mingw-w64-gcc
    ];
  };
}
