#!/usr/bin/env bash
# Pre-flight: catch the problems that otherwise show up as a confusing boot loop.
set -euo pipefail
# shellcheck source=lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
load_env
fail=0
ok()   { printf 'OK    %s\n' "$*"; }
bad()  { printf 'PROBLEM  %s\n' "$*"; fail=1; }

need docker || exit 1
command -v docker >/dev/null && docker compose version >/dev/null 2>&1 && ok "docker compose available" || bad "docker compose (v2) not available"

perms="$(stat -c '%a' "$REPO_ROOT/.env" 2>/dev/null || stat -f '%Lp' "$REPO_ROOT/.env" 2>/dev/null || echo '?')"
[[ "$perms" == "600" || "$perms" == "400" ]] && ok ".env permissions are $perms" || bad ".env permissions are $perms — run: chmod 600 .env"

[[ "${#N8N_ENCRYPTION_KEY}" -ge 32 ]] && ok "N8N_ENCRYPTION_KEY length ${#N8N_ENCRYPTION_KEY}" \
  || bad "N8N_ENCRYPTION_KEY is only ${#N8N_ENCRYPTION_KEY} chars — use 32 or more (openssl rand -hex 32)"

[[ "$POSTGRES_PASSWORD" == "change-me-strong-password" ]] && bad "POSTGRES_PASSWORD is still the example value" || ok "POSTGRES_PASSWORD changed from the example"
[[ "$N8N_ENCRYPTION_KEY" == change-me* ]] && bad "N8N_ENCRYPTION_KEY is still the example value" || ok "N8N_ENCRYPTION_KEY changed from the example"

if [[ "${N8N_BIND_ADDRESS:-127.0.0.1}" != "127.0.0.1" && "${N8N_SECURE_COOKIE:-false}" != "true" ]]; then
  bad "n8n is exposed beyond loopback but N8N_SECURE_COOKIE is not true — put TLS in front of it first"
else
  ok "n8n binding: ${N8N_BIND_ADDRESS:-127.0.0.1} (cookie secure: ${N8N_SECURE_COOKIE:-false})"
fi

if docker compose -f "$REPO_ROOT/docker-compose.yml" config >/dev/null 2>&1; then ok "docker-compose.yml renders"; else bad "docker-compose.yml does not render"; fi
exit $fail
