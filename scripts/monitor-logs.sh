#!/bin/bash
# Log monitoring with anomaly detection for Docker containers
set -euo pipefail

INTERVAL="${1:-60}"
THRESHOLD_5XX="${2:-10}"
THRESHOLD_4XX="${3:-50}"
LOG_FILE="/var/log/container-monitor.log"

log() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "${LOG_FILE}"; }

monitor() {
    while true; do
        local count_5xx count_4xx avg_response
        count_5xx=$(docker compose logs --since "${INTERVAL}s" nginx-proxy 2>/dev/null \
            | grep -cE '" (50[0-9]) ' || true)
        count_4xx=$(docker compose logs --since "${INTERVAL}s" nginx-proxy 2>/dev/null \
            | grep -cE '" (40[0-9]) ' || true)

        if [ "${count_5xx}" -gt "${THRESHOLD_5XX}" ]; then
            log "ALERT: ${count_5xx} 5XX errors in last ${INTERVAL}s (threshold: ${THRESHOLD_5XX})"
        fi
        if [ "${count_4xx}" -gt "${THRESHOLD_4XX}" ]; then
            log "WARNING: ${count_4xx} 4XX errors in last ${INTERVAL}s (threshold: ${THRESHOLD_4XX})"
        fi

        sleep "${INTERVAL}"
    done
}

monitor
