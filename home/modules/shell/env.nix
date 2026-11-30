{
  config,
  ...
}:
let
  editor = if builtins.elem "dev" config.my.enabledPacks then "nvim" else "vim";
in
{
  home.sessionPath = [
    "${config.home.homeDirectory}/.local/bin"
    "${config.xdg.dataHome}/cargo/bin"
    "${config.xdg.dataHome}/go/bin"
    "${config.xdg.dataHome}/dotnet/tools"
    "${config.xdg.configHome}/spicetify"
  ];

  home.sessionVariables = {
    XDG_CONFIG_HOME = config.xdg.configHome;
    XDG_CACHE_HOME = config.xdg.cacheHome;
    XDG_DATA_HOME = config.xdg.dataHome;
    XDG_STATE_HOME = config.xdg.stateHome;
    XDG_MUSIC_DIR = "${config.home.homeDirectory}/Music";

    EDITOR = editor;
    VISUAL = editor;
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
