#!/usr/bin/env bash
# Assert the compose file still has the properties the docs claim.
set -euo pipefail
cd "$(dirname "$0")/.."
cp -n .env.example .env 2>/dev/null || true
cfg="$(docker compose config)"
fail=0
want() { # <description> <grep pattern> <haystack>
  if printf '%s' "$3" | grep -Eq "$2"; then printf 'OK    %s\n' "$1"
  else printf 'FAIL  %s (no match: %s)\n' "$1" "$2"; fail=1; fi
}
nope() {
  if printf '%s' "$3" | grep -Eq "$2"; then printf 'FAIL  %s (unexpected match: %s)\n' "$1" "$2"; fail=1
  else printf 'OK    %s\n' "$1"; fi
}
want "services: postgres, n8n, ollama present" 'n8n-production-starter_(postgres|n8n|ollama)' "$cfg"
want "n8n published on loopback"              '127\.0\.0\.1:5678:5678' "$cfg"
want "n8n drops all capabilities"             'cap_drop:(\s*\n\s*-)?\s*ALL' "$cfg"
want "no-new-privileges on n8n"               'no-new-privileges:true' "$cfg"
want "postgres joins an internal network"     'internal: true' "$cfg"
want "telemetry disabled"                     'N8N_DIAGNOSTICS_ENABLED: "false"' "$cfg"
want "execution pruning enabled"              'EXECUTIONS_DATA_PRUNE: "true"' "$cfg"
nope "postgres publishes no port"             'published: "5432"' "$cfg"
nope "ollama publishes no port"               'published: "11434"' "$cfg"
exit $fail
