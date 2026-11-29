{
  pkgs,
  config,
  lib,
  linkFiles,
  ...
}:
let
  xdg = builtins.getEnv "XDG_CONFIG_HOME";

  dataPackages = [
    pkgs.bitwise
    pkgs.dasel
    pkgs.fq
    pkgs.jq
  ];

  diffPackages = [
    pkgs.delta
    pkgs.difftastic
  ];

  editingPackages = [
    # Dictionaries live in the Nix store under share/hunspell.
    # withDicts wraps Hunspell to prepend that directory to DICPATH.
    (pkgs.hunspell.withDicts (dicts: [
      dicts.en_GB-large
      dicts.en_US-large
    ]))
    pkgs.neovim
  ];

  formattingPackages = [
    pkgs.gersemi
    (pkgs.mdformat.withPlugins (ps: [
      ps.mdformat-gfm
      ps.mdformat-myst
    ]))
    pkgs.shfmt
  ];

  gitPackages = [
    pkgs.gh
    pkgs.git
    pkgs.git-filter-repo
    pkgs.git-lfs
  ];

  languageServerPackages = [
    pkgs.fish-lsp
    pkgs.marksman
    pkgs.neocmakelsp
    pkgs.nil
    pkgs.taplo
    pkgs.texlab
    pkgs.yaml-language-server
  ];

  lintingPackages = [
    pkgs.shellcheck
  ];

  monitoringPackages = [
    pkgs.htop
  ];

  renderingPackages = [
    pkgs.comrak
  ];

  searchPackages = [
    pkgs.fd
    pkgs.fzf
    pkgs.gnugrep
    pkgs.ripgrep
  ];

  shellPackages = [
    pkgs.direnv
    pkgs.fish
    pkgs.zoxide
  ];

  viewingPackages = [
    pkgs.bat
    pkgs.tree
  ];

  workspacePackages = [
    pkgs.shpool
    pkgs.tmux
    pkgs.zellij
  ];
in
{
  xdg.enable = true;
  xdg.configHome = lib.mkIf (xdg != "") xdg;

  home.file =
    assert lib.hasPrefix "${config.home.homeDirectory}/" config.xdg.configHome;
    linkFiles [
      {
        source = "dotconfig";
        directory = config.xdg.configHome;
      }
      {
        source = "homedir";
        directory = config.home.homeDirectory;
      }
      {
        source = "dotconfig/zsh/.homedir/.zshenv";
        directory = config.home.homeDirectory;
      }
    ];

  home.packages =
    dataPackages
    ++ diffPackages
    ++ editingPackages
    ++ formattingPackages
    ++ gitPackages
    ++ languageServerPackages
    ++ lintingPackages
    ++ monitoringPackages
    ++ renderingPackages
    ++ searchPackages
    ++ shellPackages
    ++ viewingPackages
    ++ workspacePackages;
}
