#!/bin/sh

set -eu

DATA_DIR="/var/lib/mysql"

MYSQL_ROOT_PASSWORD=$(cat /run/secrets/db_root_password)
MYSQL_PASSWORD=$(cat /run/secrets/db_password)

mkdir -p /run/mysqld
chown -R mysql:mysql /run/mysqld
chown -R mysql:mysql "$DATA_DIR"

# Initialize the database only once
if [ ! -d "$DATA_DIR/mysql" ]; then
	echo "Initializing MariaDB..."

	mariadb-install-db \
		--user=mysql \
		--datadir="$DATA_DIR"

	echo "Starting temporary MariaDB..."

	mariadbd \
		--user=mysql \
		--datadir="$DATA_DIR" \
		--socket=/run/mysqld/mysqld.sock \
		--bind-address=127.0.0.1 &

	PID=$!

	echo "Waiting for MariaDB..."

	until mariadb-admin \
		--socket=/run/mysqld/mysqld.sock \
		ping --silent >/dev/null 2>&1
	do
		sleep 1
	done

	echo "Creating database and users..."

	mariadb \
		--socket=/run/mysqld/mysqld.sock <<EOF
ALTER USER 'root'@'localhost'
IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';

CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;

CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%'
IDENTIFIED BY '${MYSQL_PASSWORD}';

GRANT ALL PRIVILEGES
ON \`${MYSQL_DATABASE}\`.*
TO '${MYSQL_USER}'@'%';

FLUSH PRIVILEGES;
EOF

	echo "Stopping temporary MariaDB..."

	mariadb-admin \
		--socket=/run/mysqld/mysqld.sock \
		-u root \
		-p"${MYSQL_ROOT_PASSWORD}" \
		shutdown

	wait "$PID"
fi

echo "Fixing permissions..."

chown -R mysql:mysql "$DATA_DIR"
chown -R mysql:mysql /run/mysqld

echo "Starting MariaDB..."

exec mariadbd \
	--user=mysql \
	--datadir="$DATA_DIR" \
	--socket=/run/mysqld/mysqld.sock \
	--bind-address=0.0.0.0 \
	--console
