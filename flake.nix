{
  description = "Dotfiles with standalone Home Manager";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    # Available to modules as pkgsStable.
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixpkgs-26.11";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    {
      nixpkgs,
      nixpkgs-stable,
      home-manager,
      ...
    }:
    let
      systems = [
        "aarch64-darwin"
        "x86_64-linux"
        "aarch64-linux"
      ];
      pkgs = nixpkgs.legacyPackages.${builtins.currentSystem};
      checkout = builtins.getEnv "PWD";
      home = builtins.getEnv "HOME";
      inherit (nixpkgs) lib;
      core = import ./nix/core.nix { inherit nixpkgs-stable; };
      mkHome =
        extraModules:
        home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          modules = [
            core
            {
              dotfiles.checkout = checkout;
              home.username = builtins.getEnv "USER";
              home.homeDirectory = home;
              home.stateVersion = "26.11";
            }
          ]
          ++ extraModules;
        };
    in
    {
      # Import from another flake to extend core; see nix/README.md.
      homeManagerModules.core = core;

      homeConfigurations =
        assert lib.assertMsg (
          lib.hasPrefix "/" checkout
          && !lib.hasPrefix "/nix/store/" checkout
          && builtins.pathExists (/. + checkout + "/nix/link-sources.nix")
        ) "Run from the dotfiles checkout root with --impure.";
        assert lib.assertMsg (lib.hasPrefix "/" home) "HOME must be an absolute path.";
        {
          core = mkHome [ ];
          personal = mkHome [ ./nix/personal.nix ];
        };

      packages = lib.genAttrs systems (system: {
        inherit (home-manager.packages.${system}) home-manager;
      });
    };
}
