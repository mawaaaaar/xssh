#!/bin/bash
set -eu

script=$PWD/start.sh
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"

# Replace the container dependencies, recording each argument separately.
step() {
    printf '<%s>' "$@" >> calls
    [[ $2 != "$fail" ]]
}
source() { NGROK_TOKEN='test token'; step source "$@"; }
service() { step service "$@"; }
ngrok() { step ngrok "$@"; }
export -f step source service ngrok
export fail

status=0
check() {
    fail=$1
    : > calls
    local rc=0
    bash "$script" > /dev/null || rc=$?
    if [[ $rc != "$2" || $(<calls) != "$3" ]]; then
        echo "Failed case $fail: exit $rc, calls: $(<calls)" >&2
        status=1
    fi
}

calls='<source></app/config.sh>'
check /app/config.sh 1 "$calls"
calls+='<service><ssh><start>'
check ssh 1 "$calls"
calls+='<service><nginx><start>'
check nginx 1 "$calls"
calls+='<ngrok><authtoken><test token>'
check authtoken 1 "$calls"
calls+='<ngrok><tcp><22><--log=stdout>'
check tcp 1 "$calls"
check none 0 "$calls"
exit "$status"
