{
  description = "Dotfiles with standalone Hjem";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    hjem.url = "github:feel-co/hjem";
    hjem.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    { nixpkgs, hjem, ... }:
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
      linkFiles = import ./nix/link-sources.nix { inherit checkout lib pkgs; };
    in
    {
      hjemConfigurations =
        assert lib.assertMsg (
          lib.hasPrefix "/" checkout
          && !lib.hasPrefix "/nix/store/" checkout
          && builtins.pathExists (/. + checkout + "/nix/link-sources.nix")
        ) "Run from the dotfiles checkout root with --impure.";
        assert lib.assertMsg (lib.hasPrefix "/" home) "HOME must be an absolute path.";
        {
          portable = import ./nix/home.nix { inherit pkgs home linkFiles; };
          personal = import ./nix/personal.nix { inherit home linkFiles; };
        };

      packages = nixpkgs.lib.genAttrs systems (system: {
        inherit (hjem.packages.${system}) hjem;
      });
    };
}
