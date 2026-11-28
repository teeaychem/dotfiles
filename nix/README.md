# Standalone Hjem

Run from the writable checkout root.
The manifest reads the live checkout from `$PWD`, targets `$HOME` and `$XDG_CONFIG_HOME`, and requires `--impure`.

Build to validate and record the selected manifest without installing home links.
Switch `portable` to apply shared links and install the package profile.
See the [root README](../readme.md) for the independent personal configuration.

```sh
nix run .#hjem -- standalone switch --flake . --flake-attr hjemConfigurations.portable --impure
nix run .#hjem -- standalone generations
nix run .#hjem -- standalone expire-generations --keep-last 10
```

Machine-specific Nix settings can be placed in `~/.config/nix/nix.local.conf`.
