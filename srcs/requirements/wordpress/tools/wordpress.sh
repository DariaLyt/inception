#!/bin/sh

set -eu 
export WP_CLI_PHP_ARGS="-d memory_limit=-1"

DB_PASSWORD=$(cat /run/secrets/db_password)
WP_ADMIN_PASSWORD=$(cat /run/secrets/wp_admin_password)
WP_USER_PASSWORD=$(cat /run/secrets/wp_user_password)

WP_PATH="/var/www/html"
mkdir -p "$WP_PATH"
cd "$WP_PATH"

echo "Waiting for MariaDB..."

until mariadb -h mariadb -u "${MYSQL_USER}" -p"${DB_PASSWORD}" -e "SELECT 1;" >/dev/null 2>&1

do
	sleep 2
done

cd /var/www/html

if [ ! -f index.php ]; then
	echo "Downloading WordPress..."
	wp core download --allow-root
fi

if ! wp core is-installed --allow-root >/dev/null 2>&1; then
	
	echo "Creating wp-config.php..."
	wp config create --dbname="${MYSQL_DATABASE}" --dbuser="${MYSQL_USER}" \
	--dbpass="${DB_PASSWORD}" --dbhost="mariadb:3306" --allow-root
	echo "Installing WordPress..."
	wp core install --url="${DOMAIN_NAME}" --title="${WORDPRESS_TITLE}" \
	--admin_user="${WORDPRESS_ADMIN_USER}" --admin_password="${WP_ADMIN_PASSWORD}" \
	--admin_email="${WORDPRESS_ADMIN_EMAIL}" --skip-email  --allow-root

	echo "Creating second user..."
	wp user create "${WORDPRESS_USER}" "${WORDPRESS_USER_EMAIL}" --user_pass="${WP_USER_PASSWORD}" \
	--role=author --allow-root
fi

echo "Fixing permissions..."
chown -R nobody:nobody "$WP_PATH"
echo "Starting PHP-FPM..."

exec php-fpm84 -F
