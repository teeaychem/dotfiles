# File search
abbr --add -- fdd 'fd --type d'
abbr --add -- fdf 'fd --type f'
abbr --add -- fda 'fd --no-ignore --hidden'
abbr --add -- fde 'fd --type f --extension'

# General tools
abbr --add -- grep 'grep --color=auto'
abbr --add -- ll 'ls -lh'
abbr --add -- treea 'tree -a --gitignore -I .git'

# Home Manager (from the checkout root)
# The Home Manager CLI forwards these settings to its own Nix invocation.
set -l hm_switch 'nix run --offline --no-update-lock-file .#home-manager -- switch --no-substitute --option tarball-ttl 4294967295 --no-update-lock-file --impure --flake'
abbr --add -- switch-dotfiles "$hm_switch .#portable"
abbr --add -- switch-personal "$hm_switch .#personal"

# Git
abbr --add -- g git
abbr --add -- gs 'git status --short --branch'
abbr --add -- gd 'git diff'
abbr --add -- gds 'git diff --staged'
abbr --add -- gl 'git l'
abbr --add -- gb 'git branch'
abbr --add -- gsw 'git switch'
abbr --add -- gwt 'git worktree'

# Python
abbr --add -- py python3
abbr --add -- python python3
abbr --add -- pyfind 'find . -name "*.py"'
abbr --add -- pygrep 'rg -g "*.py" -g "!**/site-packages/"'

# C++
abbr --add -- cxx20 'clang++ -std=c++20 -Wall -Wextra'
abbr --add -- cxx23 'clang++ -std=c++23 -Wall -Wextra'
abbr --add -- cxx20dbg 'clang++ -std=c++20 -Wall -Wextra -g -O0'
abbr --add -- cxx23dbg 'clang++ -std=c++23 -Wall -Wextra -g -O0'
