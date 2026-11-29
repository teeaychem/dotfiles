function venv-activate
    argparse --max-args=1 envrc -- $argv; or return $status

    set -l venv_root $argv[1]
    test -n "$venv_root"; or set venv_root .venv

    if set -q _flag_envrc; and not test -f "$venv_root/bin/activate"
        echo "--envrc requires $venv_root/bin/activate" >&2
        return 1
    end

    if test -f "$venv_root/bin/activate.fish"
        if not test -x "$venv_root/bin/python"; or not "$venv_root/bin/python" -c pass >/dev/null 2>&1
            echo "Unable to activate venv: $venv_root/bin/python cannot run." >&2
            return 1
        end
        source "$venv_root/bin/activate.fish"; or return $status
        echo "Activated venv: $venv_root"
    else
        echo "Unable to activate venv: $venv_root" >&2
        return 1
    end

    if set -q _flag_envrc
        # .envrc is evaluated by Bash, even when direnv is hooked into fish.
        set -l activation_path (string replace -a "'" "'\\''" -- "$venv_root/bin/activate" | string collect)
        set -l envrc_lines \
            "watch_file '$activation_path'" \
            "source '$activation_path'"

        if test -e .envrc; or test -L .envrc
            printf '.envrc already exists; unchanged. Add these lines manually:\n'
            printf '%s\n' $envrc_lines
        else
            printf '%s\n' $envrc_lines >?.envrc; or return $status
            echo 'Created .envrc. Run direnv allow to approve it.'
        end
    end
end
