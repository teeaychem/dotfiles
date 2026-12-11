{
  lib,
  pkgs,
}:
let
  # Return a (path: type: bool) predicate from root/.gitignore.
  # Interpret patterns relative to root; a missing file permits all paths.
  gitignoreFilterFor =
    root:
    let
      ignoreFile = root + "/.gitignore";
      rules = lib.optionalString (builtins.pathExists ignoreFile) (builtins.readFile ignoreFile);
    in
    pkgs.nix-gitignore.gitignoreFilter rules root;

  # List original file paths beneath source without copying contents into the store.
  # Apply ignore rules from each entry's containing directories up to checkoutRoot.
  # A directory's rules cannot override exclusions imposed by its ancestors.
  # Rejected directories are not traversed.
  filesFor =
    checkoutRoot: source:
    let
      filterForDirectory =
        root:
        let
          localFilter = gitignoreFilterFor root;
          parentFilter =
            if root == checkoutRoot then
              (_: _: true)
            else
              filterForDirectory (/. + builtins.dirOf (toString root));
        in
        path: type: parentFilter path type && localFilter path type;
    in
    lib.fileset.toList (
      lib.fileset.fromSource (
        lib.cleanSourceWith {
          src = source;
          filter = path: type: filterForDirectory (/. + builtins.dirOf path) path type;
        }
      )
    );

in
{
  # Absolute path to a writable checkout; .gitignore rules apply from here down.
  # Required: the throwing default replaces Nix's CLI report of a missing argument as a missing flake attribute.
  checkout ? throw "linkFiles: entry for source \"${source}\" needs checkout (absolute path).",
  source, # File or directory relative to checkout.
  directory, # Absolute destination directory.
}:
let
  checkoutRoot = /. + checkout;
  sourcePath = /. + "${checkout}/${source}";
  isDirectory = lib.pathIsDirectory sourcePath;
  files = if isDirectory then filesFor checkoutRoot sourcePath else [ sourcePath ];
  # Strip the source root for directories, or the parent path for single files.
  sourcePrefix = "${
    if isDirectory then toString sourcePath else builtins.dirOf (toString sourcePath)
  }/";
in
assert lib.assertMsg (
  lib.hasPrefix "/" checkout && !lib.hasPrefix "/nix/store/" checkout
) "linkFiles: checkout must be an absolute path outside the Nix store (got ${checkout}).";
assert lib.assertMsg (builtins.pathExists sourcePath)
  "linkFiles: ${toString sourcePath} does not exist.";
map (file: {
  source = toString file;
  target = "${directory}/${lib.removePrefix sourcePrefix (toString file)}";
}) files
