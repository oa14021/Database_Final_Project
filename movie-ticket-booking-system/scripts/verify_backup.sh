#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
DB_NAME="${DB_NAME:-movie_booking}"
TMP_DB="${DB_NAME}_verify"
LATEST="$(ls -t backups/daily/${DB_NAME}_*.dump | head -1)"
echo "Restoring $LATEST into $TMP_DB"
dropdb --if-exists "$TMP_DB"
createdb "$TMP_DB"
pg_restore --no-owner --dbname="$TMP_DB" "$LATEST" 2>/dev/null || true
printf '%-20s %10s %10s  %s\n' TABLE LIVE RESTORED RESULT
FAILED=0
for t in $(psql -d "$DB_NAME" -tAc "SELECT tablename FROM pg_tables WHERE schemaname='public' ORDER BY 1"); do
a="$(psql -d "$DB_NAME" -tAc "SELECT COUNT(*) FROM $t")"
b="$(psql -d "$TMP_DB" -tAc "SELECT COUNT(*) FROM $t")"
if [ "$a" = "$b" ]; then r=OK; else r=MISMATCH; FAILED=1; fi
printf '%-20s %10s %10s  %s\n' "$t" "$a" "$b" "$r"
done
dropdb "$TMP_DB"
if [ "$FAILED" -eq 0 ]; then echo "BACKUP VERIFIED: all tables restored with the same row counts"; else echo "VERIFICATION FAILED"; exit 1; fi
