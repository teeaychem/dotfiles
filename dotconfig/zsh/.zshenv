# Defaults needed by every zsh invocation, including non-login shells.
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"

export ZDOTDIR="${ZDOTDIR:-$XDG_CONFIG_HOME/zsh}"

# Packages installed in the user Nix profile.
typeset -U path
if [[ -d "$HOME/.nix-profile" ]]; then
  path=("$HOME/.nix-profile/bin" "${path[@]}")
else
  path=("$XDG_STATE_HOME/nix/profiles/profile/bin" "${path[@]}")
fi
