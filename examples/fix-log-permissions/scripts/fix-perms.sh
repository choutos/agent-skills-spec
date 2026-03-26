#!/usr/bin/env bash
# Fix Laravel log permissions on a remote host
set -euo pipefail

HOST="${1:?Usage: fix-perms.sh <ssh-host>}"

echo "Fixing log permissions on $HOST..."
ssh "$HOST" 'sudo chown -R www-data:www-data /var/www/storage/logs/ && sudo systemctl restart php8.2-fpm'
echo "Done. Verifying..."
ssh "$HOST" 'ls -la /var/www/storage/logs/laravel.log'
