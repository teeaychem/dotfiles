# dotfiles

## Nix / Hjem

From the checkout root, apply shared files and packages with `portable`.
On a personal machine, also run the second command to link `personal/`.

```sh
nix run .#hjem -- standalone switch --flake . --flake-attr hjemConfigurations.portable --impure
nix run .#hjem -- standalone switch --flake . --flake-attr hjemConfigurations.personal --impure --state-dir ~/.local/state/hjem/personal
```

When moving from the combined `mbp` configuration, run these commands in order.
Afterward, switch each independently. Use the same `--state-dir` for personal
builds, generation listings, and rollbacks.

See [the Hjem notes](nix/README.md) for bootstrap and migration from Home Manager.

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
