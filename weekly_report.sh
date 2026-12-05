#!/bin/bash
# Weekly report: emails the newest backup (if small enough) plus a status summary.
APP_DIR="$(cd "$(dirname "$0")" && pwd)"
[ -f "$APP_DIR/config.env" ] && . "$APP_DIR/config.env"

DEST="${DEST:-$APP_DIR/backups}"
BACKUP_LOG="${BACKUP_LOG:-$APP_DIR/logs/backup.log}"
MONITOR_LOG="${MONITOR_LOG:-$APP_DIR/logs/monitor.log}"
REPORT_LOG="$APP_DIR/logs/report.log"
MAX_MB="${MAX_MB:-20}"
EMAIL_TO="${EMAIL_TO:-}"

mkdir -p "$APP_DIR/logs"
log() { echo "[$(date)] $1" >> "$REPORT_LOG"; }

[ -n "$EMAIL_TO" ] || { log "EMAIL_TO not set, report skipped"; exit 0; }
command -v mutt >/dev/null || { log "mutt not installed"; exit 1; }

LATEST=$(ls -t "$DEST"/backup_*.tar.gz 2>/dev/null | head -n1)
COUNT=$(ls "$DEST"/backup_*.tar.gz 2>/dev/null | wc -l)

BODY=$(cat << BODY
Backup report - $(hostname) - $(date)

Latest backup : ${LATEST:-none found}
Backups kept  : $COUNT
Disk usage    : $(df -h / | awk 'NR==2 {print $5 " used of " $2}')

Recent backup events:
$(tail -n 10 "$BACKUP_LOG" 2>/dev/null)

Recent health checks:
$(tail -n 5 "$MONITOR_LOG" 2>/dev/null)

Recent security events:
$(tail -n 5 "$APP_DIR/logs/security.log" 2>/dev/null)
BODY
)

if [ -n "$LATEST" ] && [ $(( $(stat -c%s "$LATEST") / 1024 / 1024 )) -le "$MAX_MB" ]; then
    echo "$BODY" | mutt -s "Backup report: $(hostname)" -a "$LATEST" -- "$EMAIL_TO"
else
    echo "$BODY" | mutt -s "Backup report: $(hostname) (no attachment)" -- "$EMAIL_TO"
fi && log "Weekly report sent to $EMAIL_TO" || log "ERROR: weekly report failed"
