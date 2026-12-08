#!/bin/bash
set -e

: "${QUEUE_WORKERS:=2}"
export QUEUE_WORKERS

cd /var/www/html

if [ -n "$GOOGLE_CREDENTIALS_JSON" ]; then
    echo "$GOOGLE_CREDENTIALS_JSON" > /var/www/html/googlecloud-account.json
fi

php artisan config:cache
php artisan route:cache
php artisan view:cache
php artisan migrate --force

# artisan above runs as root and volumes mount root-owned; php-fpm and workers run as www-data
mkdir -p storage/logs storage/framework/cache/data storage/framework/sessions storage/framework/views storage/app/public
chown -R www-data:www-data storage bootstrap/cache

exec supervisord -c /etc/supervisord.conf -n
