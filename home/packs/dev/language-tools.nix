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
      # gcc y clang de Nix chocan en bin/c++. Usamos gcc + clang-tools;
      # el compilador clang del sistema queda disponible en /usr/bin.
      gcc
      clang-tools
      llvm
      cmake

      # Python
      python3
      uv

      # Rust
      rustc
      cargo
      clippy

      # Otros lenguajes
      go
      nodejs
      jdk

      # LaTeX mínimo con soporte de español.
      (texliveSmall.withPackages (ps: with ps; [ collection-langspanish ]))
      biber

      # Cross-compile: descomentar cuando se use.
      # mingw-w64-gcc
    ];
  };
}
