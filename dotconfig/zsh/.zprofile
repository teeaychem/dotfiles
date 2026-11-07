# Initialize the session environment after macOS /etc/zprofile runs path_helper.
source "$XDG_CONFIG_HOME/shell/environment.sh"

mkdir -p "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME" "$XDG_DATA_HOME" "$XDG_STATE_HOME" "$ZDOTDIR"
