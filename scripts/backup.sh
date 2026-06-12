#!/usr/bin/env bash
#
# Online SQLite backup helper (safe to run while the application is up).
# Uses the sqlite3 CLI's ".backup" command, which is WAL-aware.
#
# Usage:
#   scripts/backup.sh [db-file] [backup-dir]
#
# Defaults are taken from env vars when arguments are omitted:
#   SQLITE_DB_PATH   -> source database     (default ./data/demo-sqlite-prod.db)
#   BACKUP_DIR       -> destination dir     (default ./data/backup)
#   BACKUP_RETENTION -> backups to keep     (default 14)
#
set -euo pipefail

DB="${1:-${SQLITE_DB_PATH:-./data/demo-sqlite-prod.db}}"
BACKUP_DIR="${2:-${BACKUP_DIR:-./data/backup}}"
RETENTION="${BACKUP_RETENTION:-14}"

if ! command -v sqlite3 >/dev/null 2>&1; then
  echo "ERROR: sqlite3 CLI not found on PATH" >&2
  exit 1
fi
if [ ! -f "$DB" ]; then
  echo "ERROR: database not found: $DB" >&2
  exit 1
fi

mkdir -p "$BACKUP_DIR"
TS="$(date +%Y%m%d-%H%M%S)"
DEST="$BACKUP_DIR/backup-$TS.db"

sqlite3 "$DB" ".backup '$DEST'"
echo "Backup written: $DEST"

# Prune all but the newest $RETENTION backups.
ls -1t "$BACKUP_DIR"/backup-*.db 2>/dev/null | tail -n +"$((RETENTION + 1))" | xargs -r rm -f
echo "Retention applied: keeping newest $RETENTION backup(s) in $BACKUP_DIR"
