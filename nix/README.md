# Standalone Hjem

Run from the writable checkout root. The manifest reads the live checkout from
`$PWD`, targets `$HOME` and `$XDG_CONFIG_HOME` (default `~/.config`), and requires
`--impure`. For a fresh Nix installation, enable flakes in the environment
so both the launcher and Hjem's own Nix invocations can use them:

```sh
export NIX_CONFIG="extra-experimental-features = nix-command flakes"
```

Build to validate and record the selected manifest without installing home links.
Switch `portable` to apply shared links and install the package profile.
See the [root README](../readme.md) for the independent personal configuration.

```sh
nix run .#hjem -- standalone build --flake . --flake-attr hjemConfigurations.portable --impure
nix run .#hjem -- standalone switch --flake . --flake-attr hjemConfigurations.portable --impure
nix run .#hjem -- standalone generations
```

Links point to individual files in the checkout. Editing an existing file takes
effect immediately. Switch after adding, moving, or deleting files, or changing
ignore rules. Discovery includes untracked files and respects nested ignore rules.
Machine-specific Nix settings belong in `~/.config/nix/nix.local.conf`.

Fish includes Hjem's active package profile in its search paths. For another
shell, include `${XDG_STATE_HOME:-$HOME/.local/state}/hjem/standalone/current-profile/bin`
in PATH.

## Moving from Home Manager

Build the new configuration first. Before the first switch, release links owned
by the previous Home Manager configuration. If Home Manager manages other
configuration on this account, review that configuration before uninstalling it.
Preserve unrelated files at conflicting paths. Keep a copy of the previous
flake revision for recovery. After switching, start a new shell.
