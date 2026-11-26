#!/usr/bin/env bash
# Pull the local model into the Ollama volume. Run after `make up PROFILE=ollama`.
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
load_env
MODEL="${OLLAMA_MODEL:-qwen2.5:7b-instruct}"
log "pulling $MODEL (first run downloads several GB)"
docker compose -f "$REPO_ROOT/docker-compose.yml" --profile ollama exec -T ollama ollama pull "$MODEL"
docker compose -f "$REPO_ROOT/docker-compose.yml" --profile ollama exec -T ollama ollama list
