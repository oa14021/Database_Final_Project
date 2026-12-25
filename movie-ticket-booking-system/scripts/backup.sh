#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
DB_NAME="${DB_NAME:-movie_booking}"
mkdir -p backups/daily
FILE="backups/daily/${DB_NAME}_$(date +%Y%m%d_%H%M%S).dump"
pg_dump -d "$DB_NAME" -Fc -f "$FILE"
pg_restore --list "$FILE" > /dev/null
echo "Backup created: $FILE ($(du -h "$FILE" | cut -f1))"
find backups/daily -name "${DB_NAME}_*.dump" -mtime +7 -delete
