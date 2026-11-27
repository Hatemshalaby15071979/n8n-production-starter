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

## Ledger (sign-in / sign-out)

## [2026-11-27 05:24 EET] — sami (OpenMausBot), owner-authorised governance landing

STATUS: SIGN-IN (work in progress)

Task: Bring this repository onto the portfolio governance standard, as the owner approved in chat on 2026-11-27 ("bring the remaining eleven onto the same governance standard"). Add the missing `CONSTITUTION.md`, `GOVERNANCE.md`, `CHANGELOG.md` and root `SECURITY.md`; move the dated development timeline out of the root; land the shared root-document gate and wire it into CI.

Touched: Will add `CHANGELOG.md`, `CONSTITUTION.md`, `GOVERNANCE.md`, `SECURITY.md`, `scripts/check_root_docs.py`; move `DEVELOPMENT_LOG.md` to `docs/archive/` and repoint its references in `README.md`; correct the README sentence that said this repository has no changelog file; add one job to `.github/workflows/ci.yml`. Nothing is deleted.

Why: The working notes in this file were already unusually disciplined, but the repository had no portfolio constitution, no written policy for the root, no changelog and no root security policy — and its README asserted a deliberate absence of the changelog. That assertion appeared to be documentation drift rather than an owner decision (the same README says AI assistants drafted the documentation), so the file was added and the sentence corrected rather than left contradicting the tree.

Verification: Planned — `python3 scripts/check_root_docs.py` and `--self-test`, then the existing lint, round-trip and secret-scan jobs, then the GitHub Actions run on the landing commit.

Left undone: Nothing at sign-in.

Sensitive: `git push origin main` (owner's instruction in chat, 2026-11-27). No force push, no history rewrite, no secrets.
