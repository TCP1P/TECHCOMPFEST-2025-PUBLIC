#!/usr/bin/env bash
set -euo pipefail

: "${RSCTF_FLAG:?RSCTF_FLAG is required}"

export MYSQL_HOST=127.0.0.1
export MYSQL_USER=rsctf
export MYSQL_PASSWORD=rsctf-local-only
export MYSQL_DATABASE=money_heist

data_dir=/var/lib/rsctf-mysql
install -d -o mysql -g mysql /run/mysqld "$data_dir"
if [[ ! -d "$data_dir/mysql" ]]; then
  mariadb-install-db \
    --auth-root-authentication-method=normal \
    --user=mysql \
    --datadir="$data_dir" >/dev/null
fi

mariadbd \
  --user=mysql \
  --datadir="$data_dir" \
  --bind-address=127.0.0.1 \
  --skip-networking=0 \
  --socket=/run/mysqld/mysqld.sock &
database_pid=$!

cleanup() {
  kill "${app_pid:-}" "$database_pid" 2>/dev/null || true
  wait "${app_pid:-}" "$database_pid" 2>/dev/null || true
}
trap cleanup EXIT INT TERM

for _ in $(seq 1 60); do
  if mariadb-admin --protocol=socket --socket=/run/mysqld/mysqld.sock ping --silent; then
    break
  fi
  sleep 0.25
done
mariadb-admin --protocol=socket --socket=/run/mysqld/mysqld.sock ping --silent

mariadb --protocol=socket --socket=/run/mysqld/mysqld.sock -uroot <<'SQL'
CREATE DATABASE IF NOT EXISTS money_heist;
CREATE USER IF NOT EXISTS 'rsctf'@'127.0.0.1' IDENTIFIED BY 'rsctf-local-only';
GRANT ALL PRIVILEGES ON money_heist.* TO 'rsctf'@'127.0.0.1';
FLUSH PRIVILEGES;
SQL

mariadb --protocol=socket --socket=/run/mysqld/mysqld.sock -uroot < /app/database/init.sql
flag_base64="$(printf '%s' "$RSCTF_FLAG" | base64 -w0)"
mariadb --protocol=socket --socket=/run/mysqld/mysqld.sock -uroot money_heist \
  -e "TRUNCATE TABLE flag; INSERT INTO flag(flag) VALUES (CONVERT(FROM_BASE64('${flag_base64}') USING utf8mb4));"

runuser -u ctf -- gunicorn \
  --chdir /app/application \
  --bind 0.0.0.0:1337 \
  --workers 2 \
  --threads 2 \
  app:app &
app_pid=$!
wait -n "$app_pid" "$database_pid"
