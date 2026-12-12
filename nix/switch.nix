# Classifies the packages of a Home Manager configuration for nix/switch.
# Only packages declared outside Home Manager's own modules are considered.
# A package is checked when it is exactly pkgs.<name> or pkgsStable.<name>, where <name> is its
# pname or the name part of its derivation name (shellcheck's pname is ShellCheck).
# Anything else (overrides, wrappers, renamed or nested attributes) is not checked itself,
# but other derivations it would build are reported.
#   part = "derivations": a line "installed <drv>" for every package, and "counterpart <drv>"
#                         for the other package set's version of each checked package.
#   part = "report":      build and counterpartBuild list the derivations each dry-run would
#                         build, one per line; the report's first line is "ok" or "blocked".
{
  cfg,
  part,
  build ? "",
  counterpartBuild ? "",
}:
let
  inherit (cfg._module.args) pkgs pkgsStable;
  inherit (pkgs) lib;

  lookup =
    set: name:
    let
      r = builtins.tryEval (
        let
          v = set.${name} or null;
        in
        if builtins.isAttrs v && v ? drvPath then builtins.seq v.drvPath v else null
      );
    in
    if r.success then r.value else null;

  describe =
    p:
    let
      candidates = lib.unique [
        (p.pname or (builtins.parseDrvName p.name).name)
        (builtins.parseDrvName p.name).name
      ];
      match =
        attr:
        let
          unstable = lookup pkgs attr;
          stable = lookup pkgsStable attr;
        in
        if unstable != null && unstable.drvPath == p.drvPath then
          {
            source = "pkgs";
            counterpart = stable;
          }
        else if stable != null && stable.drvPath == p.drvPath then
          {
            source = "pkgsStable";
            counterpart = unstable;
          }
        else
          null;
      found = lib.findFirst (m: m != null) null (map match candidates);
    in
    {
      inherit (p) name drvPath;
      source = found.source or null;
      counterpartSet = if (found.source or null) == "pkgs" then "pkgsStable" else "pkgs";
      counterpartDrv = if (found.counterpart or null) == null then null else found.counterpart.drvPath;
    };

  # Home Manager's source: the directory above modules/, which declares home.packages.
  homeManagerSource = dirOf (dirOf (toString (builtins.head cfg.options.home.packages.declarations)));
  declared = lib.concatMap (d: d.value) (
    builtins.filter (
      d: !lib.hasPrefix (homeManagerSource + "/") (toString d.file)
    ) cfg.options.home.packages.definitionsWithLocations
  );
  packages = map describe (builtins.filter builtins.isAttrs declared);
  checked = builtins.filter (p: p.source != null) packages;
  unchecked = builtins.filter (p: p.source == null) packages;

  derivations =
    map (p: "installed ${p.drvPath}") packages
    ++ map (p: "counterpart ${p.counterpartDrv}") (
      builtins.filter (p: p.counterpartDrv != null) checked
    );

  lines = s: builtins.filter (l: l != "") (lib.splitString "\n" s);
  toBuild = lines build;
  counterpartToBuild = lines counterpartBuild;
  counterpartCached = drv: drv != null && !(builtins.elem drv counterpartToBuild);

  missing = builtins.filter (p: builtins.elem p.drvPath toBuild) checked;
  # Derivations to build that are not themselves installed packages.
  dependencies = builtins.filter (d: !(builtins.elem d (map (p: p.drvPath) packages))) toBuild;
  movable = builtins.filter (
    p:
    p.source == "pkgsStable" && !(builtins.elem p.drvPath toBuild) && counterpartCached p.counterpartDrv
  ) checked;

  drvName =
    d:
    let
      base = baseNameOf d;
    in
    lib.removeSuffix ".drv" (builtins.substring 33 (builtins.stringLength base) base);
  suggestion =
    p:
    if p.counterpartDrv == null then
      "not in ${p.counterpartSet}"
    else if counterpartCached p.counterpartDrv then
      "could move to ${p.counterpartSet}"
    else
      "not cached in ${p.counterpartSet} either";
  section = title: entries: lib.optionals (entries != [ ]) ([ title ] ++ map (e: "  " + e) entries);

  report = [
    (if missing == [ ] && dependencies == [ ] then "ok" else "blocked")
  ]
  ++ section "Not in the binary cache (would build):" (
    map (p: "${p.name} (${p.source}): ${suggestion p}") missing
  )
  ++ section "Would also build (dependencies):" (map drvName dependencies)
  ++ section "Could move to pkgs:" (map (p: p.name) movable)
  ++ section "Not matched to pkgs or pkgsStable (dependencies checked):" (map (p: p.name) unchecked);
in
lib.concatLines (if part == "derivations" then derivations else report)
