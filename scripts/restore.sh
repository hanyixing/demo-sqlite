#!/usr/bin/env bash
#
# Restore a SQLite database from a backup file.
# IMPORTANT: stop the application first so no connections hold the DB open.
#
# Usage:
#   scripts/restore.sh <backup-file> [target-db]
#
# target-db defaults to $SQLITE_DB_PATH, else ./data/demo-sqlite-prod.db
#
set -euo pipefail

BACKUP_FILE="${1:?Usage: restore.sh <backup-file> [target-db]}"
DB="${2:-${SQLITE_DB_PATH:-./data/demo-sqlite-prod.db}}"

if [ ! -f "$BACKUP_FILE" ]; then
  echo "ERROR: backup file not found: $BACKUP_FILE" >&2
  exit 1
fi

echo "WARNING: ensure the application is stopped before restoring."
mkdir -p "$(dirname "$DB")"

# Keep a safety copy of the current database before overwriting it.
if [ -f "$DB" ]; then
  SAFETY="$DB.pre-restore.$(date +%Y%m%d-%H%M%S)"
  cp "$DB" "$SAFETY"
  echo "Saved current database to: $SAFETY"
fi

cp "$BACKUP_FILE" "$DB"
# Drop any stale WAL/SHM sidecars so the restored file is authoritative.
rm -f "$DB-wal" "$DB-shm"

echo "Restored $DB from $BACKUP_FILE"
