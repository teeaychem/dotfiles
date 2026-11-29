# Standalone Home Manager

Run from the writable checkout root with `--impure`. Evaluation reads the checkout from
`$PWD`, the account from `$USER` and `$HOME`, and the config directory from
`$XDG_CONFIG_HOME` (default `~/.config`, inside the home directory).

Build the complete configuration for the machine (`personal` includes `portable`):

```sh
nix run .#home-manager -- build --flake .#personal --impure
```

Existing managed files resolve to the live checkout. Switch again after adding,
removing, or renaming a file. Keep the checkout at its original path.
Generations track link membership and packages. Git tracks file contents.

```sh
nix run .#home-manager -- switch --flake .#personal --impure
nix run .#home-manager -- generations
```

Machine-specific Nix settings go in `~/.config/nix/nix.local.conf`.
