#!/bin/bash

MYSQL_PASSWORD=$(cat /run/secrets/db_password)

mysqld_safe &

while ! mariadb-admin ping --silent; do
    sleep 1
done

if [ ! -d "/var/lib/mysql/${MYSQL_DATABASE}" ]; then

mariadb -e "CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;"

mariadb -e "CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';"

mariadb -e "GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';"

fi

mysqladmin shutdown

exec mysqld_safe
