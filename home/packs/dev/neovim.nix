{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf config.my.packEnabled.dev {
    programs.neovim = {
      enable = true;

      # The repo owns ~/.config/nvim; sideload provider flags through the wrapper.
      sideloadInitLua = true;

      # Plugins stay under vim.pack.
      plugins = [ ];

      # Match the previous pacman Neovim: providers stay disabled.
      withNodeJs = false;
      withPerl = false;
      withPython3 = false;
      withRuby = false;

      # External tools used by vim.pack and Neovim plugins.
      extraPackages = with pkgs; [
        tree-sitter
        git
        curl
        ripgrep
      ];
    };
  };
}
