{
  description = "Dotfiles with standalone Home Manager";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    { nixpkgs, home-manager, ... }:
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
      selectFiles = import ./nix/link-sources.nix { inherit checkout lib pkgs; };
      mkHome =
        extraModules:
        home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          modules = [
            ./nix/home.nix
            ({ config, ... }: {
              _module.args.linkFiles =
                mappings:
                lib.mkMerge (
                  map (file: {
                    ${lib.path.removePrefix (/. + home) (/. + file.target)}.source = lib.mkDefinition {
                      file = file.source;
                      value = config.lib.file.mkOutOfStoreSymlink file.source;
                    };
                  }) (lib.concatMap selectFiles mappings)
                );
              home.username = builtins.getEnv "USER";
              home.homeDirectory = home;
              home.stateVersion = "26.11";
            })
          ]
          ++ extraModules;
        };
    in
    {
      homeConfigurations =
        assert lib.assertMsg (
          lib.hasPrefix "/" checkout
          && !lib.hasPrefix "/nix/store/" checkout
          && builtins.pathExists (/. + checkout + "/nix/link-sources.nix")
        ) "Run from the dotfiles checkout root with --impure.";
        assert lib.assertMsg (lib.hasPrefix "/" home) "HOME must be an absolute path.";
        {
          portable = mkHome [ ];
          personal = mkHome [ ./nix/personal.nix ];
        };

      packages = lib.genAttrs systems (system: {
        inherit (home-manager.packages.${system}) home-manager;
      });
    };
}
