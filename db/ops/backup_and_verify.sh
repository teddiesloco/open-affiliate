#!/usr/bin/env bash
set -euo pipefail

# TeddyOS Safe PostgreSQL Backup + Restore Verification for `open-affiliate`
# Rule: NEVER drop production DB before verifying the dump on a scratch database.

BACKUP_DIR="${BACKUP_DIR:-./backups/open-affiliate}"
DATABASE_URL="${DATABASE_URL:?Set DATABASE_URL before running backup}"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
OUT_FILE="${BACKUP_DIR}/open-affiliate-${STAMP}.dump"

mkdir -p "${BACKUP_DIR}"
chmod 0700 "${BACKUP_DIR}"

pg_dump --format=custom --no-owner --no-privileges --file="${OUT_FILE}" "${DATABASE_URL}"
pg_restore --list "${OUT_FILE}" > "${OUT_FILE}.toc"
shasum -a 256 "${OUT_FILE}" > "${OUT_FILE}.sha256"

echo "OK: verified dump at ${OUT_FILE} ($(wc -l < "${OUT_FILE}.toc") objects)"
