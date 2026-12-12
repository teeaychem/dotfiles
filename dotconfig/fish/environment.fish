# Keep an inherited XDG layout, with standard defaults for a fresh login.
set -q XDG_CONFIG_HOME; or set -gx XDG_CONFIG_HOME "$HOME/.config"
set -q XDG_CACHE_HOME; or set -gx XDG_CACHE_HOME "$HOME/.cache"
set -q XDG_DATA_HOME; or set -gx XDG_DATA_HOME "$HOME/.local/share"
set -q XDG_STATE_HOME; or set -gx XDG_STATE_HOME "$HOME/.local/state"
set -q XDG_BIN_HOME; or set -gx XDG_BIN_HOME "$HOME/.local/bin"

set -gx XDG_DESKTOP_DIR "$HOME/Desktop"
set -gx XDG_DOCUMENTS_DIR "$HOME/Documents"
set -gx XDG_DOWNLOAD_DIR "$HOME/Downloads"
set -gx XDG_MUSIC_DIR "$HOME/Music"
set -gx XDG_PICTURES_DIR "$HOME/Pictures"
set -gx XDG_PUBLICSHARE_DIR "$HOME/Public"
set -gx XDG_VIDEOS_DIR "$HOME/Videos"
set -gx EDITOR "nvim"
set -gx ET_NO_TELEMETRY "1"
set -gx GFORTHHIST "$XDG_STATE_HOME/gforth/history"
set -gx ELAN_HOME "$XDG_DATA_HOME/elan"
set -gx OPAMROOT "$XDG_DATA_HOME/opam"
set -gx LESS "-RF"
set -gx LESSHISTFILE "$XDG_STATE_HOME/less/history"
set -gx MANPAGER "nvim +Man!"
set -gx PAGER "less"
set -gx IPYTHONDIR "$XDG_CACHE_HOME/ipython"
set -gx KERAS_HOME "$XDG_DATA_HOME/keras"
set -gx MPLCONFIGDIR "$XDG_CACHE_HOME/matplotlib"
set -gx PYTHONPYCACHEPREFIX "$XDG_CACHE_HOME/python_cache"
set -gx PYTHON_HISTORY "$XDG_STATE_HOME/python/history"
set -gx FD_OPTIONS "--hidden --follow"
set -gx FZF_DEFAULT_COMMAND "fd --type f --hidden --follow --exclude .git"
set -gx DICPATH "$XDG_DATA_HOME/hunspell"
set -gx DICTIONARY "en_GB"

# Resolve the checkout through the environment file’s symlink.
set -l fish_dir (path dirname (path resolve (status filename)))
set -l checkout (path resolve "$fish_dir/../..")
set -l platform (string lower -- (uname -s))
set -l profile "$HOME/.nix-profile"
if test -d "$XDG_STATE_HOME/nix/profiles/profile"; and not test -d "$profile"
    set profile "$XDG_STATE_HOME/nix/profiles/profile"
end

set -l bins "$HOME/.cargo/bin" "$checkout/scripts/$platform" "$checkout/scripts/common" \
    "$XDG_BIN_HOME" "$HOME/.local/bin" "$profile/bin" /nix/var/nix/profiles/default/bin
set -l prefix
switch $platform
    case darwin
        set prefix /opt/homebrew
    case linux
        set prefix /home/linuxbrew/.linuxbrew
end
if test -n "$prefix"
    set -a bins "$prefix/bin" "$prefix/sbin"
    set -gx HOMEBREW_BAT 1
    set -gx HOMEBREW_NO_AUTO_UPDATE 1
    set -gx HOMEBREW_NO_UPGRADE_AUTO_UPDATES_CASKS 1
    set -gx HOMEBREW_NO_ENV_HINTS 1
    contains -- "$prefix/share/info" $INFOPATH; or set -gx INFOPATH "$prefix/share/info" $INFOPATH
    contains -- '' $MANPATH; or set -gxa MANPATH ''
    contains -- "$prefix/share/man" $MANPATH; or set -gx MANPATH "$prefix/share/man" $MANPATH
end
# Include configured paths even before their directories are created.
set -l ordered_path
for dir in $bins $PATH
    contains -- "$dir" $ordered_path; or set -a ordered_path "$dir"
end
set -gx PATH $ordered_path

# Fish needs an explicit path type for colon-separated names ending in DIRS.
set -gx --path XDG_DATA_DIRS $XDG_DATA_DIRS
set -l data_dirs /usr/share /usr/local/share /nix/var/nix/profiles/default/share "$profile/share"
test -n "$prefix"; and set -a data_dirs "$prefix/share"
for dir in $data_dirs
    contains -- "$dir" $XDG_DATA_DIRS; or set -gp XDG_DATA_DIRS "$dir"
end
set -gx --path TERMINFO_DIRS $TERMINFO_DIRS
contains -- "$profile/share/terminfo" $TERMINFO_DIRS; or set -gp TERMINFO_DIRS "$profile/share/terminfo"
contains -- /usr/share/terminfo $TERMINFO_DIRS; or set -ga TERMINFO_DIRS /usr/share/terminfo

# fish derives its vendor completion and function paths from XDG_DATA_DIRS
# before config runs, so extend them for directories added above.
for dir in $XDG_DATA_DIRS
    set -l completions "$dir/fish/vendor_completions.d"
    set -l functions "$dir/fish/vendor_functions.d"
    test -d "$completions"; and not contains -- "$completions" $fish_complete_path; and set -ga fish_complete_path "$completions"
    test -d "$functions"; and not contains -- "$functions" $fish_function_path; and set -ga fish_function_path "$functions"
end
