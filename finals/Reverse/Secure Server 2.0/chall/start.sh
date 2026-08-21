#!/bin/sh
set -eu

: "${GZCTF_FLAG:?GZCTF_FLAG is required}"
flag_path="/flag_$(cat /proc/sys/kernel/random/uuid).txt"
umask 022
printf '%s\n' "$GZCTF_FLAG" > "$flag_path"
chown root:root "$flag_path"
chmod 0444 "$flag_path"
unset GZCTF_FLAG

cd /src
exec gosu ctf ./main
