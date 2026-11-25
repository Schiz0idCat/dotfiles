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
      # Nix gcc and clang conflict on bin/c++. We use gcc + clang-tools;
      # the system clang compiler remains available at /usr/bin.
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
      rustfmt
      rustPlatform.rustLibSrc

      # Otros lenguajes
      go
      nodejs
      jdk

      # Minimal LaTeX with Spanish support.
      (texliveSmall.withPackages (ps: with ps; [ collection-langspanish ]))
      biber

      # Cross-compile: uncomment when needed.
      # mingw-w64-gcc
    ];

    home.sessionVariables = {
      # rust-analyzer needs the standard library sources outside rustup.
      RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";
    };
  };
}
