# Home Manager

Run from the checkout root with `--impure`; `flake.nix` reads `$PWD`, `$USER`, `$HOME`, and `home.nix` reads `$XDG_CONFIG_HOME`.

```sh
nix run .#home-manager -- switch --flake .#personal --impure
```

Machine-specific Nix settings go in `~/.config/nix/nix.local.conf` (optional, gitignored).

## Linking

- Files are linked individually to the live checkout, so content edits apply without a switch.
  Adding, removing, or renaming a file needs a switch; moving the checkout breaks every link.
- Selection follows `.gitignore` files, not git tracking: untracked, non-ignored files are linked.
- Home Manager will not replace an existing unmanaged file; remove it or pass `-b <suffix>` to back it up.

## Extending core from another flake

Import `homeManagerModules.core` and set `dotfiles.checkout`, `home.username`,`home.homeDirectory`, and `home.stateVersion` (nothing is read from the environment).
Link the importing flake's own files with `linkFiles` and its own `checkout`.

```nix
inputs = {
  dotfiles.url = "git+ssh://git@codeberg.org/teeaychem/dot";
  nixpkgs.follows = "dotfiles/nixpkgs"; # home.nix uses nixpkgs-unstable attributes
  home-manager.follows = "dotfiles/home-manager";
};
```

```sh
nix run --inputs-from . dotfiles#home-manager -- switch --flake .#<name> --impure
```

- `--impure` is required: link selection reads the checkouts, which must exist at the
  configured paths.
- Module and package changes arrive with `nix flake update dotfiles`; linked file
  contents need no update.

## Changing the Nix files

- The flake only sees files git knows about: `git add -N` a new `.nix` file before
  evaluating.
- "does not provide attribute" can mask an evaluation error in an attribute that exists.
  Evaluate it via
  `nix eval --impure --expr '(builtins.getFlake "git+file://'"$PWD"'").homeConfigurations.<name>.activationPackage.drvPath'`.
- Check a refactor without switching by comparing
  `nix eval --impure --raw .#homeConfigurations.<name>.activationPackage.drvPath` before
  and after.
