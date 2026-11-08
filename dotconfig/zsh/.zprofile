# Initialize the session environment after macOS /etc/zprofile runs path_helper.
source "$ZDOTDIR/environment.zsh"

mkdir -p "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME" "$XDG_DATA_HOME" "$XDG_STATE_HOME" "$ZDOTDIR"
