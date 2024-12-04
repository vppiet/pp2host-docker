#!/usr/bin/env bash

set -e

# shellcheck source=/dev/null
port="$(awk -F '=' '/^NETWORK_PORT=/{print $2}' /etc/pp2host/pp2host.conf)"
curl --fail "http://localhost:$port"
