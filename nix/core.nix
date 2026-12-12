# Reusable core module: packages plus live links into a dotfiles checkout.
# Importers set dotfiles.checkout, home.username, home.homeDirectory and home.stateVersion, and evaluate with --impure (links read the checkout).
# Takes the flake's stable nixpkgs and provides it to modules as pkgsStable.
{ nixpkgs-stable }:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  selectFiles = import ./link-sources.nix { inherit lib pkgs; };
in
{
  imports = [ ./home.nix ];

  options.dotfiles.checkout = lib.mkOption {
    type = lib.types.addCheck lib.types.str (s: lib.hasPrefix "/" s && !lib.hasPrefix "/nix/store/" s);
    description = ''
      Absolute path to a writable dotfiles checkout.
      Linked files resolve to this path, so edits apply without a rebuild.
    '';
  };

  config._module.args.pkgsStable = nixpkgs-stable.legacyPackages.${pkgs.stdenv.hostPlatform.system};

  # Map { checkout, source, directory } entries to home.file out-of-store symlinks.
  # source is relative to checkout, e.g. config.dotfiles.checkout or the importing flake's own clone.
  config._module.args.linkFiles =
    mappings:
    lib.mkMerge (
      map (file: {
        ${lib.path.removePrefix (/. + config.home.homeDirectory) (/. + file.target)}.source =
          lib.mkDefinition
            {
              file = file.source;
              value = config.lib.file.mkOutOfStoreSymlink file.source;
            };
      }) (lib.concatMap selectFiles mappings)
    );
}
