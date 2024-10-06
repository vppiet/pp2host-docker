#!/usr/bin/env bash

config_path=/etc/pp2host/pp2host.conf

# shellcheck source=pp2host.conf
[ -r $config_path ] && [ -s $config_path ] && source $config_path

PUBLICITY_ARGS=""

if [ "$PUBLIC" = "no" ]; then
  PUBLICITY_ARGS="$PUBLICITY_ARGS -nopublic"
fi

if [ "$PUBLIC_WEB" = "no" ]; then
  PUBLICITY_ARGS="$PUBLICITY_ARGS -hideweb"
fi

exec stdbuf --output=L /usr/sbin/pp2host \
  -start \
  -pid /var/run/pp2host/pp2host.pid \
  -pathdata /usr/share/pp2host \
  -pathsettings /etc/pp2host/static \
  -pathlogs /etc/pp2host/static \
  -pathtemp /etc/pp2host/static \
  -port 4500 \
  -hello "$HELLO" \
  -playername "$PLAYER_NAME" \
  -playernation "$PLAYER_NATION" \
  -gamepassword "$GAME_PASSWORD" \
  -hostpassword "$HOST_PASSWORD" \
  -adminpassword "$ADMIN_PASSWORD" \
  -recmail "$REC_MAIL" \
  -recpassword "$REC_PASSWORD" \
  -minver "$MIN_CLIENT_VER" \
  -maxver "$MAX_CLIENT_VER" \
  "$PUBLICITY_ARGS"
