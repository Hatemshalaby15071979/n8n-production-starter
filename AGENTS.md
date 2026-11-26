# AGENTS.md — working notes for this repository

This repository is a single-operator tool, not a product. It is built and
maintained by one person (Hatem Shalaby, independent developer) with AI
assistants helping on documentation, script scaffolding and review.

## Ground rules

- **Evidence before claims.** Nothing in `README.md` or `docs/STATUS.md` is
  marked "done" without a command, a CI run or a file that shows it.
- **Nothing employer-specific.** No SOP text, ticket text, customer records or
  internal tool names from any employer go into this repository. Example
  workflows use invented names only.
- **Secrets never committed.** `.env` is git-ignored; `.env.example` holds
  placeholders only. CI runs a secret scan on every push.
- **Small, honest commits.** One change, one reason. Do not rewrite history to
  make a timeline look longer.
- **Say what is not ready.** Gates that are not met stay visible in
  `docs/STATUS.md` rather than being quietly dropped.

## Layout

| Path | What it is |
|---|---|
| `docker-compose.yml` | The whole stack: n8n, Postgres, optional Ollama |
| `scripts/` | Backup, restore, verification, health and pre-flight checks |
| `docs/` | Architecture, security, backup/restore, operations, status |
| `workflows/` | Starter n8n workflows (imported, never auto-activated) |
| `tests/` | Backup/restore round-trip test used by CI |
| `.github/workflows/ci.yml` | Shell lint, compose validation, JSON checks, round-trip test |
