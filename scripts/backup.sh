#!/usr/bin/env bash
# Write a verified backup archive: Postgres dump + n8n data volume + manifest.
#
#   ./scripts/backup.sh [--out DIR] [--db-only] [--include-env]
#
# Exit codes: 0 success · 1 failure (nothing usable was written)
set -euo pipefail
# shellcheck source=lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

DB_ONLY=0; INCLUDE_ENV="${BACKUP_INCLUDE_ENV:-0}"; OUT=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --out) OUT="$2"; shift 2 ;;
    --db-only) DB_ONLY=1; shift ;;
    --include-env) INCLUDE_ENV=1; shift ;;
    -h|--help) sed -n '2,6p' "$0"; exit 0 ;;
    *) die "unknown argument: $1" ;;
  esac
done

load_env
OUT="${OUT:-${BACKUP_DIR:-$REPO_ROOT/backups}}"
mkdir -p "$OUT"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
WORK="$(mktemp -d)"; trap 'rm -rf "$WORK"' EXIT
ARCHIVE="$OUT/n8n-$STAMP.tar.gz"

log "dumping postgres database '$POSTGRES_DB'"
pg_dump_cmd "$WORK/postgres.dump"
[[ -s "$WORK/postgres.dump" ]] || die "pg_dump produced an empty file"

if [[ "$DB_ONLY" -eq 0 ]]; then
  log "archiving n8n data volume"
  volume_read "${N8N_VOLUME:-n8n-production-starter_n8n-data}" "$WORK/n8n-data.tar.gz"
fi

if [[ "$INCLUDE_ENV" == "1" ]]; then
  log "including .env (contains secrets) — store this archive accordingly"
  cp "$REPO_ROOT/.env" "$WORK/env"
fi

# Manifest: every payload file is listed with its digest, so a restore can tell
# a good archive from a truncated one.
{
  printf '{\n'
  printf '  "created_at": "%s",\n' "$STAMP"
  printf '  "postgres_db": "%s",\n' "$POSTGRES_DB"
  printf '  "mode": "%s",\n' "${MODE:-compose}"
  printf '  "db_only": %s,\n' "$( [[ $DB_ONLY -eq 1 ]] && echo true || echo false )"
  printf '  "include_env": %s,\n' "$( [[ "$INCLUDE_ENV" == "1" ]] && echo true || echo false )"
  printf '  "files": [\n'
  first=1
  for f in postgres.dump n8n-data.tar.gz env; do
    [[ -f "$WORK/$f" ]] || continue
    [[ $first -eq 1 ]] || printf ',\n'; first=0
    printf '    {"path": "%s", "bytes": %s, "sha256": "%s"}' "$f" "$(wc -c <"$WORK/$f" | tr -d ' ')" "$(sha256_file "$WORK/$f")"
  done
  printf '\n  ]\n}\n'
} > "$WORK/manifest.json"

tar czf "$ARCHIVE" -C "$WORK" .
ARCHIVE_SHA="$(sha256_file "$ARCHIVE")"
printf '%s  %s\n' "$ARCHIVE_SHA" "$(basename "$ARCHIVE")" > "$ARCHIVE.sha256"

log "backup written: $ARCHIVE"
log "archive sha256: $ARCHIVE_SHA"

# Retention: keep the newest $BACKUP_KEEP archives, delete older ones.
KEEP="${BACKUP_KEEP:-7}"
mapfile -t old < <(ls -1t "$OUT"/n8n-*.tar.gz 2>/dev/null | tail -n +$((KEEP+1)))
for f in "${old[@]:-}"; do [[ -n "$f" ]] && { log "removing old archive $f"; rm -f "$f" "$f.sha256"; }; done

echo "$ARCHIVE"
