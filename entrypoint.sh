#!/bin/bash
# Container startup: mail config, cron jobs, then run cron in the foreground.
set -e
FROM_ADDR=""
if [ -f /run/secrets/msmtprc ]; then
    cp /run/secrets/msmtprc /root/.msmtprc
    chmod 600 /root/.msmtprc
    FROM_ADDR=$(awk '$1=="from" {print $2; exit}' /root/.msmtprc)
fi
{
    echo 'set sendmail="/usr/bin/msmtp"'
    echo 'set realname="Backup Monitor"'
    echo 'set use_envelope_from=yes'
    if [ -n "$FROM_ADDR" ]; then echo "set from=\"$FROM_ADDR\""; fi
} > /root/.muttrc

cat << CRON | crontab -
0 2 * * * /app/backup.sh >> /app/logs/cron.log 2>&1
*/30 * * * * /app/monitor.sh >> /app/logs/cron.log 2>&1
0 8 * * 0 /app/weekly_report.sh >> /app/logs/cron.log 2>&1
*/5 * * * * /app/ddos_check.sh >> /app/logs/cron.log 2>&1
0 1 * * * freshclam --quiet >> /app/logs/cron.log 2>&1
30 3 * * * /app/malware_scan.sh >> /app/logs/cron.log 2>&1
CRON
exec cron -f
