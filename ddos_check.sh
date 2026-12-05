#!/bin/bash
# Flags a possible connection flood (DDoS indicator) and emails the top IPs.
APP_DIR="$(cd "$(dirname "$0")" && pwd)"
[ -f "$APP_DIR/config.env" ] && . "$APP_DIR/config.env"

LOG="$APP_DIR/logs/security.log"
STAMP="$APP_DIR/logs/.last_ddos_alert"
MAX_CONN="${MAX_CONN:-500}"
MAX_SYN="${MAX_SYN:-100}"
MAX_PER_IP="${MAX_PER_IP:-100}"
EMAIL_TO="${EMAIL_TO:-}"
mkdir -p "$APP_DIR/logs"

TOTAL=$(ss -tn state established | tail -n +2 | wc -l)
SYN=$(ss -tn state syn-recv | tail -n +2 | wc -l)
TOP=$(ss -tn state established | tail -n +2 | awk '{print $4}' \
      | sed 's/:[0-9]*$//' | sort | uniq -c | sort -rn | head -5)
TOP_COUNT=$(echo "$TOP" | head -n1 | awk '{print $1}')
TOP_COUNT="${TOP_COUNT:-0}"

echo "[$(date)] connections=$TOTAL syn_recv=$SYN top_ip=$TOP_COUNT" >> "$LOG"

REASON=""
[ "$TOTAL" -gt "$MAX_CONN" ] && REASON="$REASON total connections $TOTAL (limit $MAX_CONN);"
[ "$SYN" -gt "$MAX_SYN" ] && REASON="$REASON half-open connections $SYN (limit $MAX_SYN);"
[ "$TOP_COUNT" -gt "$MAX_PER_IP" ] && REASON="$REASON one IP has $TOP_COUNT connections (limit $MAX_PER_IP);"

if [ -n "$REASON" ]; then
    echo "[$(date)] ALERT: possible flood:$REASON" >> "$LOG"
    if [ -n "$EMAIL_TO" ] && command -v mutt >/dev/null \
       && [ -z "$(find "$STAMP" -mmin -60 2>/dev/null)" ]; then
        {
            echo "Possible DDoS or connection flood on $(hostname) at $(date)"
            echo "Reasons:$REASON"
            echo
            echo "Top addresses (connections, address):"
            echo "$TOP"
        } | mutt -s "SECURITY ALERT: connection flood on $(hostname)" -- "$EMAIL_TO"
        touch "$STAMP"
    fi
fi
