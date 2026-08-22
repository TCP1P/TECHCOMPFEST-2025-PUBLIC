#!/usr/bin/env bash
set -euo pipefail

: "${RSCTF_FLAG:?RSCTF_FLAG is required}"

export FLAG="$RSCTF_FLAG"
export SECRET="$RSCTF_FLAG"
export APPFLAG="$RSCTF_FLAG"
export APPNAME="Admin"
export APPURL="http://127.0.0.1:8080/"
export APPURLREGEX='^http://127\.0\.0\.1:8080/.*$'
export APPLIMIT="2"
export APPLIMITTIME="60"
export USE_PROXY="1"
export BROWSER="chromium"

pids=()
cleanup() {
  if ((${#pids[@]})); then
    kill "${pids[@]}" 2>/dev/null || true
    wait "${pids[@]}" 2>/dev/null || true
  fi
}
trap cleanup EXIT INT TERM

/opt/challenge/challenge-web &
pids+=("$!")
/opt/mitmproxy/bin/mitmdump -p 8080 --set block_global=false \
  -s /opt/challenge/proxy.py --mode reverse:http://127.0.0.1:8081 &
pids+=("$!")
node /opt/challenge/bot/index.js &
pids+=("$!")
nginx -g 'daemon off;' &
pids+=("$!")

wait -n "${pids[@]}"
