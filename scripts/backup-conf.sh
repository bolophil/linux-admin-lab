#!/usr/bin/env bash
#
# backup-conf.sh - Simple /etc configuration backup script
# Intended to be run by systemd (see systemd/backup-conf.service)
#

set -euo pipefail

BACKUP_SRC="/etc"
BACKUP_DEST="/var/backups/linux-admin-lab"
TIMESTAMP="$(date +'%Y%m%d-%H%M%S')"
HOSTNAME="$(hostname -s)"
ARCHIVE_NAME="${HOSTNAME}-etc-${TIMESTAMP}.tar.gz"
ARCHIVE_PATH="${BACKUP_DEST}/${ARCHIVE_NAME}"
RETENTION_DAYS=14

log() {
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] $*"
}

# Ensure backup destination exists
if [[ ! -d "$BACKUP_DEST" ]]; then
    log "Creating backup destination directory: $BACKUP_DEST"
    mkdir -p "$BACKUP_DEST"
    chmod 700 "$BACKUP_DEST"
fi

log "Starting /etc backup to ${ARCHIVE_PATH}"

# Create the archive
tar -czpf "$ARCHIVE_PATH" "$BACKUP_SRC"

log "Backup complete."

# Apply retention policy
log "Removing backups older than ${RETENTION_DAYS} days..."
find "$BACKUP_DEST" -type f -name "${HOSTNAME}-etc-*.tar.gz" -mtime +"$RETENTION_DAYS" -print -delete

log "Backup and cleanup finished successfully."
