---
name: fix-log-permissions
description: >
  Fix Laravel log file permission errors after deployment. Use when seeing
  "UnexpectedValueException: Permission denied" for storage/logs/laravel.log,
  or after any deployment that may change file ownership.
  Triggers on: laravel, log permissions, www-data, storage/logs, permission denied.
---

# Fix Laravel Log Permissions

## Symptoms
- `UnexpectedValueException: .../storage/logs/laravel.log Permission denied`
- Application returns 500 errors after deployment
- Log file owned by `root` instead of `www-data`

## Fix

```bash
# Fix ownership
sudo chown -R www-data:www-data /var/www/storage/logs/

# Restart PHP-FPM (adjust version as needed)
sudo systemctl restart php8.2-fpm
```

Or use the script: `scripts/fix-perms.sh <ssh-host>`

## Root Cause

Deployment runs as root, creating or modifying log files with root ownership.
The web server (www-data) then can't write to them.

## Prevention

Add to post-deploy hook:
```bash
chown -R www-data:www-data /var/www/storage/logs/
```
