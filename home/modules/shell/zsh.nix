{
  config,
  pkgs,
  ...
}:
{
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    dotDir = "${config.xdg.configHome}/zsh";

    oh-my-zsh = {
      enable = true;
      plugins = [
        "git"
        "sudo"
        "copyfile"
      ];
      theme = "";
    };

    plugins = [
      {
        name = "zsh-autosuggestions";
        src = "${pkgs.zsh-autosuggestions}/share/zsh-autosuggestions";
      }
      {
        name = "fzf-tab";
        src = "${pkgs.zsh-fzf-tab}/share/fzf-tab";
      }
    ];

    syntaxHighlighting.enable = true;

    initContent = ''
      source "${config.my.dotfilesDir}/.config/zsh/init.zsh"
    '';

    history = {
      size = 5000;
      save = 5000;
      path = "${config.xdg.stateHome}/zsh/.zsh_history";
      append = true;
      share = true;
      ignoreSpace = true;
      ignoreAllDups = true;
      saveNoDups = true;
      findNoDups = true;
    };
  };

  xdg.configFile."zsh/init.zsh".source =
    config.my.dotfile ".config/zsh/init.zsh";
  xdg.configFile."zsh/aliases.zsh".source =
    config.my.dotfile ".config/zsh/aliases.zsh";
}
