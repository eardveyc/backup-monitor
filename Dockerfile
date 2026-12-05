FROM ubuntu:24.04
ARG DEBIAN_FRONTEND=noninteractive
ARG TZ=Asia/Manila
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       cron procps iproute2 msmtp mutt ca-certificates tzdata clamav \
    && ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone \
    && (freshclam || true) \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY backup.sh monitor.sh weekly_report.sh ddos_check.sh malware_scan.sh entrypoint.sh ./
RUN chmod +x *.sh
ENTRYPOINT ["/app/entrypoint.sh"]
