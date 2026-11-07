{
  config,
  lib,
  linkFiles,
  pkgs,
  ...
}:
let
  cfg = config.dotfiles;
  platform = pkgs.stdenv.hostPlatform.parsed.kernel.name;

  /*nixfmt:disable*/
  configLinks = map (source: linkFiles {
    inherit source;
    directory = config.xdg.configHome;
  }) [
    "dotconfig"
  ];
  /*nixfmt:enable*/

  /*nixfmt:disable*/
  homeLinks = map (source: linkFiles {
    inherit source;
    directory = config.home.homeDirectory;
  }) [
    "homedir"
    "dotconfig/zsh/.homedir/.zshenv"
  ];
  /*nixfmt:enable*/

  /*nixfmt:disable*/
  scriptLinks = map (source: linkFiles {
    inherit source;
    directory = "${config.home.homeDirectory}/.local/bin";
  }) (
    [ "scripts/common" ]
    ++ lib.optional
      (builtins.pathExists (/. + "${cfg.checkout}/scripts/${platform}"))
      "scripts/${platform}"
  );
  /*nixfmt:enable*/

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
    pkgs.hunspell
    pkgs.neovim
  ];

  formattingPackages = [
    pkgs.gersemi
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
    pkgs.tmux
    pkgs.zellij
  ];

  # Provide the same session environment in fish syntax for the native config.
  fishSessionVariables = pkgs.runCommandLocal "hm-session-vars.fish"
    { nativeBuildInputs = [ pkgs.buildPackages.babelfish ]; }
    ''
      mkdir -p "$out/etc/profile.d"
      babelfish < ${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh > "$out/etc/profile.d/hm-session-vars.fish"
    '';

in
{
  imports = [
    ./reload-home-manager.nix
    (import ./aliases.nix {
      files = [ ../dotconfig/shell/aliases.toml ];
    })
  ];

  options.dotfiles = {
    checkout = lib.mkOption {
      type = lib.types.str;
      default = "${config.home.homeDirectory}/dotfiles";
      description = "Absolute path to the writable dotfiles checkout.";
    };
  };

  config = {
    assertions = [
      {
        assertion = lib.hasPrefix "/" cfg.checkout && !(lib.hasPrefix "/nix/store/" cfg.checkout);
        message = "dotfiles.checkout must point to an absolute, writable checkout path.";
      }
    ];

    home.sessionVariables = lib.mergeAttrsList (
      map (file: import file { inherit config; }) [
        ./session-variables.nix
      ]
    );

    home.sessionPath = [
      "${config.home.homeDirectory}/.cargo/bin"
      "${config.home.homeDirectory}/.local/bin"
      "${config.home.sessionVariables.ELAN_HOME}/bin"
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
      ++ workspacePackages
      ++ [ fishSessionVariables ];

    xdg.enable = true;

    # Keep these application configs in their native formats.
    home.file = lib.mergeAttrsList (homeLinks ++ scriptLinks);

    xdg.configFile = lib.mergeAttrsList configLinks;
  };
}
