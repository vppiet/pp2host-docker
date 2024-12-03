#!/usr/bin/env bash

# Contains parts from pp2host deb package's init.d file by Procyon Products

config_dir=/etc/pp2host

change_config () { sed -i "s/^\($1\)=.*/\1=\"$2\"/" $config_dir/pp2host.conf; }

if [ ! -f "$config_dir/CONTAINER-INITIALISATION" ]; then
  mapfile -t passwords < <(pwgen -1 --secure 8 3)
  change_config HELLO "Pro Pilkki 2 Server"
  change_config GAME_PASSWORD "${passwords[0]}"
  change_config ADMIN_PASSWORD "${passwords[1]}"
  change_config HOST_PASSWORD "${passwords[2]}"
  change_config MIN_CLIENT_VER "1.9.0"
  touch $config_dir/CONTAINER-INITIALISATION
  echo Replaced HELLO, GAME_PASSWORD, ADMIN_PASSWORD, HOST_PASSWORD, and \
    MIN_CLIENT_VER in $config_dir/pp2host.conf
fi

# shellcheck source=/dev/null
source $config_dir/pp2host.conf

ARGS=(
  -start
  -noquotes
  -pid "{/var/run/pp2host/pp2host.pid}"
  -pathdata "{/usr/share/pp2host}"
  -pathsettings "{$config_dir/static}"
  -pathlogs "{$config_dir/static}"
  -pathtemp "{$config_dir/static}"
  -port "$NETWORK_PORT"
  -hello "{$HELLO}"
  -playername "{$PLAYER_NAME}"
  -playernation "{$PLAYER_NATION}"
  -gamepassword "{$GAME_PASSWORD}"
  -hostpassword "{$HOST_PASSWORD}"
  -adminpassword "{$ADMIN_PASSWORD}"
  -recmail "{$REC_MAIL}"
  -recpassword "{$REC_PASSWORD}"
  -minver "{$MIN_CLIENT_VER}"
  -maxver "{$MAX_CLIENT_VER}"
)

[[ "$PUBLIC" = "no" ]] && ARGS+=("-nopublic")
[[ "$PUBLIC_WEB" = "no" ]] && ARGS+=("-hideweb")

exec coreutils stdbuf --error=L --output=L /usr/sbin/pp2host "${ARGS[@]}"
