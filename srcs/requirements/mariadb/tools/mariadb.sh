#!/bin/sh

set -eu

DATA_DIR="/var/lib/mysql"

# Read Docker secrets
MYSQL_ROOT_PASSWORD=$(cat /run/secrets/db_root_password)
MYSQL_PASSWORD=$(cat /run/secrets/db_password)

# Create runtime directory
mkdir -p /run/mysqld
chown -R mysql:mysql /run/mysqld "$DATA_DIR"

# First start only
if [ ! -d "$DATA_DIR/mysql" ]; then
	echo "Initializing MariaDB..."

	mariadb-install-db \
		--user=mysql \
		--datadir="$DATA_DIR"

	echo "Starting temporary MariaDB..."

	mariadbd \
		--user=mysql \
		--datadir="$DATA_DIR" \
		--bind-address=127.0.0.1 \
		--skip-networking=0 &

	PID=$!

	echo "Waiting for MariaDB..."

	until mariadb-admin ping --silent >/dev/null 2>&1
	do
		sleep 1
	done

	echo "Creating database and users..."

	mariadb -u root <<EOF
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
		-u root \
		-p"${MYSQL_ROOT_PASSWORD}" shutdown

	wait "$PID"
fi

echo "Starting MariaDB..."

exec mariadbd \
	--user=mysql \
	--console
