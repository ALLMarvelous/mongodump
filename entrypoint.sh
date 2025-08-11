#!/bin/bash

set -e

# Set default cron schedule if not provided
CRON_SCHEDULE="${CRON_SCHEDULE:-0 2 * * *}"

echo "$(date): Starting mongodump container initialization"
echo "$(date): Cron schedule set to: $CRON_SCHEDULE"

# Create environment file for cron
echo "$(date): Exporting environment variables for cron"
env | grep -E '^(MONGO_|AWS_)' > /etc/environment || true
echo "$(date): Environment variables exported:"
cat /etc/environment

# Write the cron job with environment loading and proper newline
echo "$(date): Creating cron job file"
cat > /etc/cron.d/mongo-backup << EOF
SHELL=/bin/bash
PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin
$CRON_SCHEDULE root . /etc/environment; /usr/local/bin/backup.sh >> /var/log/backup.log 2>&1

EOF

chmod 0644 /etc/cron.d/mongo-backup
echo "$(date): Cron job file created with permissions 0644"

echo "$(date): Cron job content:"
cat /etc/cron.d/mongo-backup

touch /var/log/backup.log

echo "$(date): Cron job scheduled with: $CRON_SCHEDULE" >> /var/log/backup.log
echo "$(date): Environment variables available:" >> /var/log/backup.log
env | grep -E '^(MONGO_|AWS_)' >> /var/log/backup.log 2>/dev/null || echo "No MONGO_ or AWS_ variables found" >> /var/log/backup.log

echo "$(date): Registering cron job with crontab"
crontab /etc/cron.d/mongo-backup

echo "$(date): Active crontab entries:"
crontab -l

echo "$(date): Starting cron daemon"

tail -f /var/log/backup.log &
exec cron -f