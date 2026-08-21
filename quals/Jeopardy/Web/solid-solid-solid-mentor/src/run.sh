#!/bin/sh
set -eu
: "${RSCTF_FLAG:?RSCTF_FLAG is required}"
printf '%s\n' "$RSCTF_FLAG" > /app/flag.txt
unset RSCTF_FLAG

while true; do
    python3 app.py
    sleep 1
done
