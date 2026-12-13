{
  pkgs,
  pkgsStable,
  config,
  lib,
  linkFiles,
  ...
}:
let
  xdg = builtins.getEnv "XDG_CONFIG_HOME";

  buildToolPackages = [
    pkgs.cmake
    pkgs.lld
    pkgs.ninja
  ];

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
    pkgs.nixfmt
    pkgs.prettier
    pkgs.tex-fmt
  ];

  gitPackages = [
    pkgs.gh
    pkgs.git
    pkgs.git-filter-repo
    pkgs.git-lfs
  ];

  languageServerPackages = [
    pkgs.fish-lsp
    pkgsStable.marksman
    pkgs.neocmakelsp
    pkgs.nil
    pkgs.rust-analyzer
    pkgs.taplo
    pkgs.texlab
    pkgs.yaml-language-server
  ];

  languageToolPackages = [
    pkgs.lua5_5
    pkgs.lua55Packages.luarocks
    pkgs.tree-sitter
    pkgs.uv
    pkgs.z3
  ];

  lintingPackages = [
    pkgs.shellcheck
    pkgs.ruff
    pkgs.ty
    pkgs.typos
    pkgsStable.pre-commit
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
    pkgs.poppler-utils
    pkgs.tree
  ];

  workspacePackages = [
    (
      if pkgs.stdenv.hostPlatform.isLinux then
        pkgs.symlinkJoin {
          name = "shpool-with-sssd";
          paths = [ pkgs.shpool ];
          nativeBuildInputs = [ pkgs.makeWrapper ];

          postBuild = ''
            wrapProgram "$out/bin/shpool" \
              --prefix LD_LIBRARY_PATH : "${pkgs.sssd}/lib"
          '';
        }
      else
        pkgs.shpool
    )
    pkgs.tmux
    pkgs.zellij
  ];
in
{
  xdg.enable = true;
  xdg.configHome = lib.mkIf (xdg != "") xdg;

  home.file = linkFiles [
    {
      inherit (config.dotfiles) checkout;
      source = "dotconfig";
      directory = config.xdg.configHome;
    }
    {
      inherit (config.dotfiles) checkout;
      source = "homedir";
      directory = config.home.homeDirectory;
    }
  ];

  # Puts `home-manager` on PATH, e.g. for `home-manager news`.
  programs.home-manager.enable = true;

  home.packages =
    buildToolPackages
    ++ dataPackages
    ++ diffPackages
    ++ editingPackages
    ++ formattingPackages
    ++ gitPackages
    ++ languageServerPackages
    ++ languageToolPackages
    ++ lintingPackages
    ++ monitoringPackages
    ++ renderingPackages
    ++ searchPackages
    ++ shellPackages
    ++ viewingPackages
    ++ workspacePackages;
}
