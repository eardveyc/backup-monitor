#!/bin/bash
# Starts (or restarts) the backup-monitor container. Run from the project folder.
cd "$(dirname "$0")" || exit 1
mkdir -p backups logs
docker rm -f backup-monitor 2>/dev/null
docker run -d --network host --name backup-monitor --restart unless-stopped \
  -v "$PWD/backups:/app/backups" \
  -v "$PWD/logs:/app/logs" \
  -v "$HOME/important-files:/root/important-files:ro" \
  -v "$PWD/config.env:/app/config.env:ro" \
  -v "$HOME/.msmtprc:/run/secrets/msmtprc:ro" \
  backup-monitor
