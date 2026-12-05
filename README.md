# Backup & Monitor

Bash scripts that automate compressed backups and system monitoring on Linux, scheduled with cron.

## Features
- Compressed, timestamped backups (`tar.gz`)
- Automatic cleanup of backups older than 7 days
- Logs disk, memory and CPU usage
- Warning when disk usage goes above 80%
- Scheduled with cron

## Tools
Bash, cron, tar, Linux (Ubuntu)

## Usage
```bash
chmod +x backup.sh monitor.sh
./backup.sh
./monitor.sh
```

## Cron schedule
0 2 * * * /home/<user>/backup-monitor/backup.sh
*/30 * * * * /home/<user>/backup-monitor/monitor.sh


## Sample log output
(paste a few lines from logs/monitor.log here)

## Quick install
```bash
git clone https://github.com/eardveyc/backup-monitor.git
cd backup-monitor
sudo ./install.sh your_username
```
This installs dependencies, creates the user if needed, copies the scripts, and schedules the cron jobs.

## Security alerts
- `ddos_check.sh` runs every 5 minutes. It counts active and half-open connections and connections per IP,
  and emails the top source addresses when a limit in `config.env` is passed (max one email per hour).
  This is detection and alerting only; it does not block traffic.
- `malware_scan.sh` runs daily with ClamAV on the backed-up folder and emails if infected files are found.
- Virus signatures are refreshed nightly with `freshclam`.
- The container runs with `--network host` so it can see the host's real connections.

Alerts and scan results are written to `logs/security.log`.
