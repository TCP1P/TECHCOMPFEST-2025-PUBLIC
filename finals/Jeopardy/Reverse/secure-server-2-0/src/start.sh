#!/bin/sh
set -eu

: "${RSCTF_FLAG:?RSCTF_FLAG is required}"
flag_path="/flag_$(cat /proc/sys/kernel/random/uuid).txt"
umask 022
printf '%s\n' "$RSCTF_FLAG" > "$flag_path"
chown root:root "$flag_path"
chmod 0444 "$flag_path"
unset RSCTF_FLAG

cd /src
exec gosu ctf ./main
