#!/bin/sh
set -eu

: "${RSCTF_FLAG:?RSCTF_FLAG is required}"
export APPFLAG="$RSCTF_FLAG"
unset RSCTF_FLAG

node /app/index.js &
php_fpm_bin=$(find /usr/sbin -maxdepth 1 -type f -name 'php-fpm*' | sort | head -n 1)
: "${php_fpm_bin:?php-fpm executable was not installed}"
php_version=${php_fpm_bin##*php-fpm}
sed -i "s#php[0-9.]*-fpm.sock#php${php_version}-fpm.sock#" /etc/nginx/conf.d/default.conf
"$php_fpm_bin" -D
service mariadb start
mysql -u root -e "CREATE DATABASE IF NOT EXISTS secret;"
mysql -u root -e "CREATE USER IF NOT EXISTS 'username'@'%' IDENTIFIED BY 'password';"
mysql -u root -e "GRANT ALL PRIVILEGES ON secret.* TO 'username'@'%';"
exec nginx -g 'daemon off;'
