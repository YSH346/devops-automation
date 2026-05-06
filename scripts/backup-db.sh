#!/bin/bash
set -euo pipefail

DB_CONTAINER="${1:-postgres-db}"
DB_NAME="${2:-appdb}"
DB_USER="${3:-appuser}"
BACKUP_DIR="/opt/backups/postgres"
RETENTION_DAYS=14
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="${BACKUP_DIR}/${DB_NAME}_${TIMESTAMP}.sql.gz"

log() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*"; }

prune_old_backups() {
    log "Pruning backups older than ${RETENTION_DAYS} days..."
    find "${BACKUP_DIR}" -name "${DB_NAME}_*.sql.gz" -mtime "+${RETENTION_DAYS}" -delete 2>/dev/null || true
    log "Old backups pruned."
}

check_disk_space() {
    local available
    available=$(df --output=avail "${BACKUP_DIR}" | tail -1)
    if [ "${available}" -lt 1048576 ]; then
        log "ERROR: Less than 1GB available in ${BACKUP_DIR}. Aborting."
        exit 1
    fi
}

main() {
    mkdir -p "${BACKUP_DIR}"
    check_disk_space
    log "Starting backup of '${DB_NAME}' from container '${DB_CONTAINER}'..."
    docker exec "${DB_CONTAINER}" pg_dump -U "${DB_USER}" -d "${DB_NAME}" --no-owner --no-acl \
        | gzip > "${BACKUP_FILE}"
    local size
    size=$(du -h "${BACKUP_FILE}" | cut -f1)
    log "Backup completed: ${BACKUP_FILE} (${size})"
    prune_old_backups
}

main
