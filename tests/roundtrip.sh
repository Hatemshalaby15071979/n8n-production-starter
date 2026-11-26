#!/usr/bin/env bash
# The drill that makes the backup claim true: dump -> destroy -> restore -> compare.
# Runs on any machine with docker compose. CI runs exactly this file.
set -euo pipefail
cd "$(dirname "$0")/.."
export MODE=compose
PROJECT=n8n-production-starter
VOL="${PROJECT}_n8n-data"

cleanup() { docker compose down -v --remove-orphans >/dev/null 2>&1 || true; rm -f .env; }
trap cleanup EXIT
fail() { printf 'FAIL  %s\n' "$*" >&2; exit 1; }

cp .env.example .env
chmod 600 .env
python3 - <<'PY'
import pathlib, re, secrets
p = pathlib.Path(".env"); t = p.read_text()
t = re.sub(r"^POSTGRES_PASSWORD=.*$", "POSTGRES_PASSWORD=ci-only-password", t, flags=re.M)
t = re.sub(r"^N8N_ENCRYPTION_KEY=.*$", "N8N_ENCRYPTION_KEY=" + secrets.token_hex(32), t, flags=re.M)
p.write_text(t)
PY

echo "== 1/7 start postgres"
docker compose up -d postgres
for i in $(seq 1 60); do
  docker compose exec -T postgres pg_isready -U n8n -d n8n >/dev/null 2>&1 && { echo "   ready after ${i}s"; break; }
  sleep 1
done
docker compose exec -T postgres pg_isready -U n8n -d n8n >/dev/null || fail "postgres never became ready"

echo "== 2/7 seed known rows"
docker compose exec -T postgres psql -q -U n8n -d n8n <<'SQL'
create table if not exists workflow_entity (id text primary key, name text not null, active boolean default false);
insert into workflow_entity values ('wf-1','Daily digest',true),('wf-2','Invoice sync',false),('wf-3','Rota export',true)
on conflict (id) do update set name = excluded.name, active = excluded.active;
SQL
q() { docker compose exec -T postgres psql -tA -U n8n -d n8n -c "$1" | tr -d '\r'; }
before="$(q "select md5(string_agg(id||name||active, ',' order by id)) from workflow_entity;")"
echo "   checksum before: $before"

echo "== 3/7 put a sentinel in the n8n data volume"
docker run --rm -v "${VOL}:/data" alpine:3 sh -c 'printf "restored-ok\n" > /data/sentinel.txt'

echo "== 4/7 back up"
./scripts/backup.sh --out ./backups --include-env >/dev/null
ARCHIVE="$(ls -1t ./backups/n8n-*.tar.gz | head -1)"
echo "   archive: $ARCHIVE ($(wc -c <"$ARCHIVE" | tr -d ' ') bytes)"
./scripts/verify-backup.sh "$ARCHIVE" >/dev/null || fail "archive failed manifest verification"

echo "== 5/7 destroy"
docker compose exec -T postgres psql -q -U n8n -d n8n -c "drop table if exists workflow_entity;"
docker run --rm -v "${VOL}:/data" alpine:3 sh -c 'rm -f /data/sentinel.txt'
left="$(q "select count(*) from information_schema.tables where table_name='workflow_entity';")"
[ "$left" = "0" ] || fail "the table survived the destroy step, so the restore proves nothing"
[ -z "$(docker run --rm -v ${VOL}:/data alpine:3 sh -c 'cat /data/sentinel.txt 2>/dev/null' || true)" ] || fail "sentinel survived"

echo "== 6/7 restore the database and compare"
ASSUME_YES=1 ./scripts/restore.sh "$ARCHIVE" --db-only >/dev/null
after="$(q "select md5(string_agg(id||name||active, ',' order by id)) from workflow_entity;")"
echo "   checksum after:  $after"
[ "$after" = "$before" ] || fail "restored data does not match what was dumped"

echo "== 7/7 restore the n8n data volume"
ASSUME_YES=1 ./scripts/restore.sh "$ARCHIVE" >/dev/null
docker run --rm -v "${VOL}:/data" alpine:3 sh -c 'cat /data/sentinel.txt' | grep -q restored-ok \
  || fail "sentinel file was not restored into the volume"

echo
echo "PASS  backup -> destroy -> restore -> compare, database and volume"
