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

exec supervisord -c /etc/supervisord.conf -n
