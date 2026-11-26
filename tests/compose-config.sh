#!/usr/bin/env bash
# Assert that the compose file still keeps the guarantees README.md and
# docs/STATUS.md claim.
#
# The config Compose renders is parsed as JSON instead of searched with grep:
# Compose emits a port as a host_ip/target/published block and a capability
# list as its own block, so text patterns silently miss both. That is exactly
# what made this check report a failure on a compose file that was correct.
set -euo pipefail
cd "$(dirname "$0")/.."

command -v docker >/dev/null 2>&1 || { echo "FAIL  docker is not on PATH"; exit 1; }
if [ ! -f .env ]; then cp .env.example .env; chmod 600 .env; fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

render_json() { # <output file> [profile]
  local out="$1" profile="${2:-}" yaml
  if [ -n "$profile" ]; then
    docker compose --profile "$profile" config --format json >"$out" 2>/dev/null && return 0
    yaml="$tmp/${profile}.yaml"
    docker compose --profile "$profile" config >"$yaml"
  else
    docker compose config --format json >"$out" 2>/dev/null && return 0
    yaml="$tmp/main.yaml"
    docker compose config >"$yaml"
  fi
  # Older Compose has no --format json: it still renders normalised YAML.
  python3 - "$yaml" "$out" <<'PY'
import json, sys
import yaml
with open(sys.argv[1], encoding="utf-8") as handle:
    json.dump(yaml.safe_load(handle), open(sys.argv[2], "w", encoding="utf-8"))
print("NOTE  this Compose version has no 'config --format json'; converted its YAML instead")
PY
}

if ! render_json "$tmp/main.json"; then
  echo "FAIL  the compose file does not render (docker compose config failed)"
  exit 1
fi
render_json "$tmp/ollama.json" ollama

if ! docker compose config >/dev/null 2>&1; then
  echo "FAIL  docker compose config reported a problem"
  exit 1
fi

python3 tests/compose-guarantees.py "$tmp/main.json" "$tmp/ollama.json" docker-compose.yml
