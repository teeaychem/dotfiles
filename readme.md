# dotfiles

## Nix / Home Manager

From the checkout root, with Nix and its `nix-command` and `flakes` features enabled:

```sh
nix run .#home-manager -- build --flake .#portable --impure
nix run .#home-manager -- switch --flake .#portable --impure
nix run .#home-manager -- switch --flake .#mbp --impure
```

Config files remain editable in the checkout. See [the Home Manager notes](nix/README.md)
for linking behavior and configuration options.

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

## packages

Run from the checkout root.

```sh
brew bundle --file ./brew/Brewfile.core

# brew bundle --file ./brew/Brewfile
```

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

## debugging tools

The package lists provide GDB and an LLVM LLDB adapter.
`scripts/common/lldb-dap` resolves Homebrew's keg-only LLVM installation and Ubuntu's versioned adapter names.

Pet uses the Python interpreter selected for the project, so install debugpy in that environment.
For a uv project:

```sh
uv add --dev debugpy
```
