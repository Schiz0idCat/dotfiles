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
        src = "${pkgs.zsh-fzf-tab}/share/zsh-fzf-tab";
      }
      {
        name = "zsh-syntax-highlighting";
        src = "${pkgs.zsh-syntax-highlighting}/share/zsh-syntax-highlighting";
      }
    ];

    initContent = ''
      # Línea en blanco entre el último comando y el prompt
      function preexec() {
        __last_command="$1"
        __command_ran=1
      }

      function precmd() {
        if [[ $__command_ran == 1 && $__last_command != clear && $__last_command != reset ]]; then
          print
        fi
        unset __command_ran
        unset __last_command
      }

      zstyle ':completion:*' matcher-list 'r:|=*' 'l:|=* r:|=*'
      zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
      zstyle ':fzf-tab:complete:cd:*' fzf-preview 'lsd --color=always $realpath'

      [ -d "$XDG_STATE_HOME/zsh" ] || mkdir -p "$XDG_STATE_HOME/zsh"
      bindkey '^k' history-search-backward
      bindkey '^j' history-search-forward

      source ${config.xdg.configHome}/zsh/aliases.zsh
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

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
    options = [
      "--cmd"
      "cd"
    ];
  };

  programs.oh-my-posh = {
    enable = true;
    configFile = ../../terminal/ohmyposh/ohmyposhrc.toml;
  };

  xdg.configFile."zsh/aliases.zsh".source = ../../terminal/zsh/aliases.zsh;

  home.sessionPath = [
    "${config.home.homeDirectory}/.local/bin"
    "${config.xdg.dataHome}/cargo/bin"
    "${config.xdg.dataHome}/go/bin"
    "${config.xdg.dataHome}/dotnet/tools"
    "${config.xdg.configHome}/spicetify"
  ];

  home.sessionVariables = {
    EDITOR = "nvim";
    TERMINAL = "kitty";
    XCURSOR_THEME = "capitaine-cursors";
    XCURSOR_SIZE = "32";

    GIT_CONFIG_HOME = "${config.xdg.configHome}/git";
    GIT_IGNORE = "${config.xdg.configHome}/git/ignore";
    GIT_ATTRIBUTES = "${config.xdg.configHome}/git/attributes";
    GIT_CREDENTIALS = "${config.xdg.configHome}/git/credentials";
    GIT_K = "${config.xdg.configHome}/git/gitk";

    CARGO_HOME = "${config.xdg.dataHome}/cargo";
    RUSTUP_HOME = "${config.xdg.dataHome}/rustup";

    GOPATH = "${config.xdg.dataHome}/go";
    GOMODCACHE = "${config.xdg.cacheHome}/go/mod";

    NPM_CONFIG_USERCONFIG = "${config.xdg.configHome}/npm/npmrc";
    NPM_CONFIG_CACHE = "${config.xdg.cacheHome}/npm";
    NPM_CONFIG_TMP = "${config.xdg.cacheHome}/npm/tmp";

    NUGET_PACKAGES = "${config.xdg.cacheHome}/NuGetPackages";
    DOTNET_CLI_HOME = "${config.xdg.dataHome}/dotnet";

    PYTHON_HISTORY = "${config.xdg.stateHome}/python_history";
    IPYTHONDIR = "${config.xdg.configHome}/ipython";

    COPILOT_HOME = "${config.xdg.configHome}/copilot";
    DOCKER_CONFIG = "${config.xdg.configHome}/docker";
    GNUPGHOME = "${config.xdg.dataHome}/gnupg";

    TEXMFHOME = "${config.xdg.dataHome}/texmf";
    TEXMFVAR = "${config.xdg.cacheHome}/texlive/texmf-var";
    TEXMFCONFIG = "${config.xdg.configHome}/texlive/texmf-config";

    SPICETIFY_CONFIG_HOME = "${config.xdg.configHome}/spicetify";
    MOZ_DATA_PATH = "${config.xdg.configHome}/mozilla";

    MAVEN_OPTS = "-Dmaven.repo.local=${config.xdg.dataHome}/maven/repository";
    MAVEN_ARGS = "--settings ${config.xdg.configHome}/maven/settings.xml";
    GRADLE_USER_HOME = "${config.xdg.dataHome}/gradle";
    _JAVA_OPTIONS = "-Djava.util.prefs.userRoot=${config.xdg.configHome}/java";
  };
}
