# BookOrbit

Run these commands in a POSIX shell from this directory on the Docker host.
Use local storage for the library and data directories.

```sh
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
bookorbit_data="$XDG_DATA_HOME/bookorbit"
mkdir -p "$HOME/Media/Books" "$bookorbit_data/app" "$bookorbit_data/postgres"
(
    set -Ce
    umask 077
    db_password=$(openssl rand -hex 24)
    jwt_secret=$(openssl rand -hex 32)
    setup_token=$(openssl rand -hex 16)
    printf 'POSTGRES_PASSWORD=%s\nJWT_SECRET=%s\nSETUP_BOOTSTRAP_TOKEN=%s\nPUID=%s\nPGID=%s\n' \
        "$db_password" "$jwt_secret" "$setup_token" "$(id -u)" "$(id -g)" \
        > "$bookorbit_data/bookorbit.env"
)
```

Keep the existing environment file if you have already generated it. Start or
restart the services with:

```sh
docker compose --env-file "$XDG_DATA_HOME/bookorbit/bookorbit.env" up -d --wait
```

Open <http://localhost:13379> on the Docker host or use the host's LAN address
with port `13379` from another device. Enter `SETUP_BOOTSTRAP_TOKEN` from
`bookorbit.env` to create the first administrator. Add a library using the
container path `/books`.

Set `BOOKORBIT_BOOKS_DIR` in `bookorbit.env` to use a different host folder.
Set `PUID` and `PGID` to an account with write access to that folder. For a
different listener, set `BOOKORBIT_LISTEN` to `address:port`. Set `APP_URL`
to the URL clients will use so that BookOrbit generates links that work from
those devices.

[Upstream installation guide](https://bookorbit.app/installation)
