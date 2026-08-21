#!/bin/sh
set -eu
: "${GZCTF_FLAG:?GZCTF_FLAG is required}"
printf '%s\n' "$GZCTF_FLAG" > /app/flag.txt
unset GZCTF_FLAG

while true; do
    python3 app.py
    sleep 1
done
