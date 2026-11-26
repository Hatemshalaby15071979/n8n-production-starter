#!/usr/bin/env bash
# Ask the stack whether it is actually up.
set -euo pipefail
# shellcheck source=lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
load_env

PORTS="${N8N_PORT:-5678}"
BASE="http://${N8N_BIND_ADDRESS:-127.0.0.1}:${PORTS}"
fail=0
check() { # <label> <url>
  if curl -fsS --max-time 5 "$2" >/dev/null 2>&1; then printf 'OK    %s\n' "$1"
  else printf 'FAIL  %s (%s)\n' "$1" "$2"; fail=1; fi
}
check "n8n liveness  (GET /healthz)"          "$BASE/healthz"
check "n8n readiness (GET /healthz/readiness)" "$BASE/healthz/readiness"

if [[ "${MODE:-compose}" != "direct" ]]; then
  printf '%-6s %s\n' "$(docker compose -f "$REPO_ROOT/docker-compose.yml" ps -q postgres >/dev/null 2>&1 && echo OK || echo FAIL)" "postgres container present"
  docker compose -f "$REPO_ROOT/docker-compose.yml" exec -T postgres \
    pg_isready -U "$POSTGRES_USER" -d "$POSTGRES_DB" >/dev/null 2>&1 \
    && printf 'OK    postgres accepting connections\n' || { printf 'FAIL  postgres not accepting connections\n'; fail=1; }
fi
exit $fail
