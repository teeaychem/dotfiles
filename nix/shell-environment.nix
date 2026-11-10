{
  config,
  lib,
  pkgs,
  ...
}:
let
  platform = pkgs.stdenv.hostPlatform.parsed.kernel.name;
  brewPrefixes = {
    darwin = "/opt/homebrew";
    linux = "/home/linuxbrew/.linuxbrew";
  };
  brewPrefix = brewPrefixes.${platform} or null;

  sessionEnvironment =
    pkgs.runCommandLocal "shell-environment" { nativeBuildInputs = [ pkgs.buildPackages.babelfish ]; }
      ''
        mkdir -p "$out"
        printf '%s\n' 'unset __HM_SESS_VARS_SOURCED' > "$out/environment.sh"
        cat ${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh >> "$out/environment.sh"
        babelfish < "$out/environment.sh" > "$out/environment.fish"
      '';
in
{
  home.sessionVariables = {
    # Directories
    XDG_DESKTOP_DIR = "${config.home.homeDirectory}/Desktop";
    XDG_DOCUMENTS_DIR = "${config.home.homeDirectory}/Documents";
    XDG_DOWNLOAD_DIR = "${config.home.homeDirectory}/Downloads";
    XDG_MUSIC_DIR = "${config.home.homeDirectory}/Music";
    XDG_PICTURES_DIR = "${config.home.homeDirectory}/Pictures";
    XDG_PUBLICSHARE_DIR = "${config.home.homeDirectory}/Public";
    XDG_VIDEOS_DIR = "${config.home.homeDirectory}/Videos";

    # Editing
    EDITOR = "nvim";

    # Eternal Terminal
    ET_NO_TELEMETRY = "1";

    # Forth
    GFORTHHIST = "${config.xdg.stateHome}/gforth/history";

    # Lean
    ELAN_HOME = "${config.home.homeDirectory}/.local/opt/elan";

    # OCaml
    OPAMROOT = "${config.xdg.dataHome}/opam";

    # Paging
    LESS = "-RF";
    LESSHISTFILE = "${config.xdg.stateHome}/less/history";
    MANPAGER = "nvim +Man!";
    PAGER = "less";

    # Python
    IPYTHONDIR = "${config.xdg.cacheHome}/ipython";
    KERAS_HOME = "${config.xdg.dataHome}/keras";
    MPLCONFIGDIR = "${config.xdg.cacheHome}/matplotlib";
    PYTHONPYCACHEPREFIX = "${config.xdg.cacheHome}/python_cache";
    PYTHON_HISTORY = "${config.xdg.stateHome}/python/history";

    # Search
    FD_OPTIONS = "--hidden --follow";
    FZF_DEFAULT_COMMAND = "fd --type f --hidden --follow --exclude .git";

    # Spelling
    DICPATH = "${config.xdg.dataHome}/hunspell";
    DICTIONARY = "en_GB";

  }
  // lib.optionalAttrs (brewPrefix != null) {
    # Homebrew
    HOMEBREW_BAT = "1";
    HOMEBREW_NO_AUTO_UPDATE = "1";
    HOMEBREW_NO_UPGRADE_AUTO_UPDATES_CASKS = "1";
    HOMEBREW_NO_ENV_HINTS = "1";
  };

  home.sessionPath = [
    "${config.home.homeDirectory}/.cargo/bin" # Rust tools installed with Cargo
    "${config.home.homeDirectory}/.local/bin" # User scripts
    "${config.home.sessionVariables.ELAN_HOME}/bin" # Lean toolchains
    "${config.home.profileDirectory}/bin" # User Nix profile
    "/nix/var/nix/profiles/default/bin" # System Nix profile
  ]
  ++ lib.optionals (brewPrefix != null) [
    "${brewPrefix}/bin"
    "${brewPrefix}/sbin"
  ];

  home.sessionSearchVariables = {
    XDG_DATA_DIRS = [
      "${config.home.profileDirectory}/share"
      "/nix/var/nix/profiles/default/share"
      "/usr/local/share"
      "/usr/share"
    ];
  }
  // lib.optionalAttrs (brewPrefix != null) {
    FPATH = [ "${brewPrefix}/share/zsh/site-functions" ];
    INFOPATH = [ "${brewPrefix}/share/info" ];
    MANPATH = [
      "${brewPrefix}/share/man"
      ""
    ];
  };

  xdg.configFile = {
    "zsh/environment.zsh".source = "${sessionEnvironment}/environment.sh";
    "fish/environment.fish".source = "${sessionEnvironment}/environment.fish";
  };
}
