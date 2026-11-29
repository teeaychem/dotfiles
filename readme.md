# dotfiles

## Nix / Home Manager

From the writable checkout root, switch the complete configuration for this machine.
Use `portable` for shared files and packages, or `personal` to include the files under `personal/` as well.

```sh
nix run .#home-manager -- switch --flake .#portable --impure
# On a personal machine use this instead:
nix run .#home-manager -- switch --flake .#personal --impure
```

See the [Home Manager notes](nix/README.md) for build commands and checkout requirements.

## fish

Fish loads its environment and abbreviations from `dotconfig/fish/environment.fish` and `dotconfig/fish/aliases.fish`. After switching once to install the checkout links, start a new Fish session to pick up edits.

```sh
fish_plugins_sync
```

```sh
ssh -t HOST '/home/linuxbrew/.linuxbrew/bin/fish -l'
```

## scripts

The shell PATH includes `scripts/<platform>/` (darwin or linux), then `scripts/common/`, directly from the checkout. After switching once to apply this PATH, start a new shell. New executable scripts are available immediately.

## Brew

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

Run from the checkout root.

```sh
brew bundle --file ./brew/Brewfile.core

# brew bundle --file ./brew/Brewfile
```
