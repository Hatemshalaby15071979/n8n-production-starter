#!/usr/bin/env bash
# Restore from an archive written by backup.sh.
#
#   ./scripts/restore.sh backups/n8n-<stamp>.tar.gz            # db + n8n volume
#   ./scripts/restore.sh ... --db-only                         # db only
#
# Destructive: the database restore uses --clean --if-exists, so tables that are
# not in the archive are dropped. It asks for confirmation unless ASSUME_YES=1.
set -euo pipefail
# shellcheck source=lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

ARCHIVE="${1:-}"; shift || true
DB_ONLY=0
for a in "$@"; do case "$a" in --db-only) DB_ONLY=1 ;; *) die "unknown argument: $a" ;; esac; done
[[ -n "$ARCHIVE" && -f "$ARCHIVE" ]] || die "usage: restore.sh <archive.tar.gz> [--db-only]"

load_env
WORK="$(mktemp -d)"; trap 'rm -rf "$WORK"' EXIT
tar xzf "$ARCHIVE" -C "$WORK"
[[ -f "$WORK/manifest.json" ]] || die "archive has no manifest.json"

"$(dirname "${BASH_SOURCE[0]}")/verify-backup.sh" "$ARCHIVE" || die "archive failed verification — refusing to restore"

if [[ "${ASSUME_YES:-0}" != "1" ]]; then
  printf 'This restores "%s" INTO the live database "%s". Tables missing from the archive will be dropped.\n' "$(basename "$ARCHIVE")" "$POSTGRES_DB" >&2
  read -r -p 'Type "restore" to continue: ' answer
  [[ "$answer" == "restore" ]] || die "cancelled"
fi

log "restoring postgres database '$POSTGRES_DB'"
pg_restore_cmd "$WORK/postgres.dump"

if [[ "$DB_ONLY" -eq 0 && -f "$WORK/n8n-data.tar.gz" ]]; then
  log "restoring n8n data volume (stop n8n first, or restart it afterwards)"
  if [[ "${MODE:-compose}" == "direct" ]]; then
    log "MODE=direct: skipped n8n volume restore (no docker volume in this mode)"
  else
    docker compose -f "$REPO_ROOT/docker-compose.yml" stop n8n >/dev/null 2>&1 || true
    volume_write "${N8N_VOLUME:-n8n-production-starter_n8n-data}" "$WORK/n8n-data.tar.gz"
    # Bring n8n back only if this stack actually has that container: in the CI
    # drill the stack is started with postgres alone, and "compose start" on a
    # service that was never created is an error rather than a no-op.
    if [[ -n "$(docker compose -f "$REPO_ROOT/docker-compose.yml" ps -a --quiet n8n 2>/dev/null)" ]]; then
      docker compose -f "$REPO_ROOT/docker-compose.yml" start n8n >/dev/null 2>&1 || true
      log "n8n restarted to pick up the restored volume"
    else
      log "no n8n container in this stack — volume restored, nothing to restart"
    fi
  fi
fi

log "restore complete from $ARCHIVE"
