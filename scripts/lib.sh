#!/usr/bin/env bash
# Shared helpers for the scripts in this directory. Sourced, never executed.

log()  { printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$*" >&2; }
die()  { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
need() { command -v "$1" >/dev/null 2>&1 || die "required command not found: $1"; }

# Load .env from the repository root unless MODE=direct (CI passes env itself).
load_env() {
  local root; root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
  REPO_ROOT="$root"
  if [[ "${MODE:-compose}" != "direct" ]]; then
    [[ -f "$root/.env" ]] || die ".env not found. Copy .env.example to .env and fill it in."
    set -a; # shellcheck disable=SC1091
    . "$root/.env"; set +a
  fi
  : "${POSTGRES_USER:?POSTGRES_USER is not set}"
  : "${POSTGRES_DB:=n8n}"
}

sha256_file() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | awk '{print $1}'
  else shasum -a 256 "$1" | awk '{print $1}'; fi
}

# Run psql/pg_dump/pg_restore either through the compose container (default) or
# against a directly reachable server (MODE=direct, used by CI).
pg_dump_cmd() {
  local out="$1"
  if [[ "${MODE:-compose}" == "direct" ]]; then
    need pg_dump
    PGPASSWORD="${POSTGRES_PASSWORD:-}" pg_dump -h "${PGHOST:-127.0.0.1}" -p "${PGPORT:-5432}" \
      -U "$POSTGRES_USER" -d "$POSTGRES_DB" -Fc -f "$out"
  else
    need docker
    docker compose -f "$REPO_ROOT/docker-compose.yml" exec -T postgres \
      pg_dump -U "$POSTGRES_USER" -d "$POSTGRES_DB" -Fc > "$out"
  fi
}

pg_restore_cmd() {
  local in="$1"
  if [[ "${MODE:-compose}" == "direct" ]]; then
    need pg_restore
    PGPASSWORD="${POSTGRES_PASSWORD:-}" pg_restore -h "${PGHOST:-127.0.0.1}" -p "${PGPORT:-5432}" \
      -U "$POSTGRES_USER" -d "$POSTGRES_DB" --clean --if-exists --no-owner "$in"
  else
    need docker
    docker compose -f "$REPO_ROOT/docker-compose.yml" exec -T postgres \
      pg_restore -U "$POSTGRES_USER" -d "$POSTGRES_DB" --clean --if-exists --no-owner < "$in"
  fi
}

# Copy a tar stream into (or out of) a docker named volume, without the
# service that owns the volume having to be running.
volume_write() { # <volume> <tarfile>
  need docker
  docker run --rm -i -v "$1:/data" alpine:3 sh -c 'tar xzf - -C /data' < "$2"
}
volume_read() { # <volume> <tarfile>
  need docker
  docker run --rm -v "$1:/data:ro" alpine:3 tar czf - -C /data . > "$2"
}
