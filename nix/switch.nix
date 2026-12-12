# Classifies the packages of a Home Manager configuration for nix/switch.
# Only packages declared outside Home Manager's own modules are considered.
# A package is checked when it is exactly pkgs.<name> or pkgsStable.<name>, where <name> is its
# pname or the name part of its derivation name (shellcheck's pname is ShellCheck);
# anything else (overrides, wrappers, renamed or nested attributes) is listed as not checked.
#   build = null:   the derivations to dry-run, one per line.
#   build = string: the dry-run's derivations to build, one per line; returns the report,
#                   whose first line is "ok" or "blocked".
{
  cfg,
  build ? null,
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
            inherit attr;
            source = "pkgs";
            counterpart = stable;
          }
        else if stable != null && stable.drvPath == p.drvPath then
          {
            inherit attr;
            source = "pkgsStable";
            counterpart = unstable;
          }
        else
          null;
      found = lib.findFirst (m: m != null) null (map match candidates);
    in
    {
      inherit (p) name drvPath;
      attr = found.attr or null;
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

  derivations = lib.unique (
    lib.concatMap (p: [ p.drvPath ] ++ lib.optional (p.counterpartDrv != null) p.counterpartDrv) checked
  );

  toBuild = builtins.filter (l: l != "") (lib.splitString "\n" build);
  cached = drv: drv != null && !(builtins.elem drv toBuild);

  missing = builtins.filter (p: !cached p.drvPath) checked;
  movable = builtins.filter (
    p: p.source == "pkgsStable" && cached p.drvPath && cached p.counterpartDrv
  ) checked;
  unchecked = map (p: p.name) (builtins.filter (p: p.source == null) packages);

  suggestion =
    p:
    if p.counterpartDrv == null then
      "not in ${p.counterpartSet}"
    else if cached p.counterpartDrv then
      "could move to ${p.counterpartSet}"
    else
      "not cached in ${p.counterpartSet} either";
  section = title: lines: lib.optionals (lines != [ ]) ([ title ] ++ map (l: "  " + l) lines);

  report = [
    (if missing == [ ] then "ok" else "blocked")
  ]
  ++ section "Not in the binary cache (would build):" (
    map (p: "${p.name} (${p.source}): ${suggestion p}") missing
  )
  ++ section "Could move to pkgs:" (map (p: p.name) movable)
  ++ section "Not checked:" unchecked;
in
lib.concatLines (if build == null then derivations else report)
