# From nix/emacs/ with Nix flakes enabled:
#   nix build                    # Creates ./result pointing to the package.
#   nix run . -- -Q -nw          # Try terminal Emacs directly
#   nix profile add .            # Build and install into nix user profile
#   nix flake update nixpkgs     # Update release and dependencies
{
  description = "Terminal Emacs";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    # Optional upstream snapshot. Enable together with the src and version below.
    # Review release patches for fixes already upstream, then run nix flake lock.
    # To advance the snapshot later, run nix flake update emacs-src.
    # emacs-src = {
    #   type = "github";
    #   owner = "emacs-mirror";
    #   repo = "emacs";
    #   ref = "emacs-31";
    #   flake = false;
    # };
  };

  outputs =
    inputs@{ nixpkgs, ... }:
    {
      packages =
        nixpkgs.lib.genAttrs
          [
            "aarch64-darwin"
            "aarch64-linux"
            "x86_64-linux"
          ]
          (
            system:
            let
              pkgs = nixpkgs.legacyPackages.${system};
              emacs = pkgs.emacs31-nox.override {
                noGui = true;
                withX = false;
                withNS = false;
                withPgtk = false;
                withNativeCompilation = true;
                withTreeSitter = true;
                withSQLite3 = true;
                withDbus = false;
                withMailutils = false;
                withCompressInstall = false;
              };
              configuredEmacs = emacs.overrideAttrs (old: {
                # src = inputs.emacs-src;
                # version = "31-git-${inputs.emacs-src.shortRev}";
                configureFlags = nixpkgs.lib.unique (
                  builtins.filter (flag: flag != "--with-native-compilation") old.configureFlags
                  ++ [
                    "--program-transform-name=s/^ctags$/ctags.emacs/"
                    "--without-pgtk"
                    "--without-ns"
                    "--without-gsettings"
                    "--with-sound=no"
                    "--with-gnutls"
                    "--with-xml2"
                    "--with-sqlite3"
                    "--with-modules"
                    "--with-native-compilation=aot"
                    "--with-threads"
                    "--with-file-notification=yes"
                  ]
                );
              });
            in
            {
              default =
                if pkgs.stdenv.hostPlatform.isLinux then
                  pkgs.symlinkJoin {
                    name = "emacs-with-sssd";
                    paths = [ configuredEmacs ];
                    nativeBuildInputs = [ pkgs.makeWrapper ];

                    postBuild = ''
                      wrapProgram "$out/bin/emacs" \
                        --prefix LD_LIBRARY_PATH : "${pkgs.sssd}/lib"
                    '';
                  }
                else
                  configuredEmacs;
            }
          );
    };
}
