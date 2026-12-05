#!/bin/bash
# Backup script: compress a folder, delete old backups, email only on failure.
APP_DIR="$(cd "$(dirname "$0")" && pwd)"
[ -f "$APP_DIR/config.env" ] && . "$APP_DIR/config.env"

SOURCE="${SOURCE:-$HOME/important-files}"
DEST="${DEST:-$APP_DIR/backups}"
LOG="${BACKUP_LOG:-$APP_DIR/logs/backup.log}"
RETENTION_DAYS="${RETENTION_DAYS:-7}"
EMAIL_TO="${EMAIL_TO:-}"

mkdir -p "$DEST" "$(dirname "$LOG")"
DATE=$(date +%Y-%m-%d_%H-%M-%S)
FILE="$DEST/backup_$DATE.tar.gz"
log() { echo "[$(date)] $1" >> "$LOG"; }

if tar -czf "$FILE" "$SOURCE" 2>/dev/null; then
    log "SUCCESS: Backup created at $FILE"
else
    log "ERROR: Backup failed"
    if [ -n "$EMAIL_TO" ] && command -v mutt >/dev/null; then
        echo "Backup failed on $(hostname) at $(date)." | mutt -s "BACKUP FAILED on $(hostname)" -- "$EMAIL_TO"
    fi
    exit 1
fi

find "$DEST" -name "backup_*.tar.gz" -mtime +"$RETENTION_DAYS" -delete
log "Old backups cleaned up"
