# n8n-production-starter — common tasks.
# `make` with no target prints this help.
SHELL := /bin/bash
COMPOSE := docker compose

.PHONY: help up down restart logs ps healthz backup restore verify-backup pin doctor shell-db
help:
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN{FS=":.*?## "}{printf "  \033[36m%-16s\033[0m %s\n", $$1, $$2}'

up: ## Start the stack (add PROFILE=ollama for local models)
	$(COMPOSE) $(if $(PROFILE),--profile $(PROFILE),) up -d
	@$(COMPOSE) ps

down: ## Stop the stack, keep volumes
	$(COMPOSE) down

restart: ## Restart n8n only
	$(COMPOSE) restart n8n

logs: ## Follow n8n logs
	$(COMPOSE) logs -f --tail=100 n8n

ps: ## Show container status
	$(COMPOSE) ps

healthz: ## Check liveness and readiness
	./scripts/healthcheck.sh

doctor: ## Check .env, permissions, ports and config before starting
	./scripts/doctor.sh

backup: ## Write a verified backup archive into ./backups
	./scripts/backup.sh

restore: ## Restore from an archive: make restore FILE=backups/xxx.tar.gz
	@test -n "$(FILE)" || { echo "usage: make restore FILE=backups/<archive>.tar.gz"; exit 2; }
	./scripts/restore.sh "$(FILE)"

verify-backup: ## Verify an archive's manifest: make verify-backup FILE=...
	@test -n "$(FILE)" || { echo "usage: make verify-backup FILE=backups/<archive>.tar.gz"; exit 2; }
	./scripts/verify-backup.sh "$(FILE)"

pin: ## Print the digests the current image tags resolve to
	@for img in $(shell $(COMPOSE) config --images 2>/dev/null); do \
	  echo "$$img"; docker buildx imagetools inspect $$img 2>/dev/null | sed -n 's/^Digest:/  /p' || echo "  (imagetools unavailable)"; \
	done

shell-db: ## Open psql inside the postgres container
	$(COMPOSE) exec postgres psql -U "$${POSTGRES_USER:-n8n}" -d "$${POSTGRES_DB:-n8n}"
