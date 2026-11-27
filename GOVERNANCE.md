# GOVERNANCE.md — Operating Policy & Repo Map for n8n Production Starter

> Companion to `CONSTITUTION.md` (the *why* — philosophy and clean-code policy, which
> this file enforces operationally) and `AGENTS.md` (working notes and the ledger).
> Read all three before acting. This file may be updated by any agent **as a logged
> governance change**; the CONSTITUTION itself is owner-only.

## 1. Repository map

Authoritative directory map for **n8n Production Starter**. Any file you add, move,
rename, or delete gets reflected here in the same landing.

| Path | Purpose (one line) |
|---|---|
| `docker-compose.yml` | The whole stack: n8n, PostgreSQL, and an optional local model behind a profile. |
| `scripts/` | Backup, restore, verification, health and pre-flight checks. |
| `tests/` | The backup/restore round-trip drill, the compose-config check and the workflow check. |
| `workflows/` | Starter n8n workflows. They are imported, never auto-activated. |
| `docs/` | Architecture, security, backup and restore, operations, status. |
| `docs/archive/` | One-off and historical records — the development timeline. |
| `.github/` | CI: lint and config, the round-trip drill, and the secret scan. |
| `Makefile` | One-command entry points; `make` with no target prints the help. |
| `.env.example` | The environment contract. `.env` is git-ignored and holds the real values. |

## 2. Documentation policy (what belongs where)

**Root holds only the requested set** — nothing else:

| File | State | Purpose |
|---|---|---|
| `README.md` | required | The single source of truth: what this is, why it's here, how to use it — in simple English for a professional reader. Carries the Helix Solutions logo. |
| `AGENTS.md` | required | Working notes for agents, plus the sign-in/out ledger. |
| `CONSTITUTION.md` | required | The owner's engineering philosophy and clean-code policy (unified across every repo). |
| `GOVERNANCE.md` | required | This file: repo map, documentation policy, sync policy, archiving rules. |
| `CHANGELOG.md` | standard | Dated user-visible changes. |
| `LICENSE` / `LICENSE.md` | standard | MIT, unless the repo states otherwise. |
| `SECURITY.md` | standard | Threat-model summary and vulnerability reporting; the full posture is `docs/SECURITY.md`. |

**Everything else lives in `docs/`** — reports, audit logs, execution plans, research
notes, ADRs, runbooks, anything dated or one-off. No stray `.md`/`.txt` at the root.
If a document at the root is not in the table above, move it to `docs/` (or
`docs/archive/` if it is historical) and record the move in the `AGENTS.md` ledger.

### Two changes that reconciled the root with this table, both worth knowing

- **`CHANGELOG.md` is new.** The README used to say "there is no separate changelog
  file: the release notes are the changelog". That was not a decision the owner made —
  the README says in the same breath that AI assistants drafted the documentation — so
  it was documentation drift, and the portfolio standard requires the file. The README
  sentence was corrected in the same landing rather than left contradicting the tree.
- **`DEVELOPMENT_LOG.md` moved to `docs/archive/`.** It is the dated account of how this
  repository was actually built, and it does not change; that makes it historical. Its
  three references in `README.md` were repointed.

## 3. Synchronization & harmony policy

The owner's rule: **the repository's actual status must match its README at all times,
locally and remotely.**

1. `README.md` is the canonical account. There is no landing page to mirror here.
2. When reality changes, update `README.md` **first**.
3. Every sanctioned change is committed **and pushed** to the default branch, so the
   GitHub copy, the local working copy, and any local platform that reads the repo
   all show the same truth.
4. A number published anywhere (README, badge, `docs/STATUS.md`) must be reproducible
   from this repository. A stale figure is removed, not left to rot. Gates that are not
   met stay visible in `docs/STATUS.md` rather than being quietly dropped.

## 4. Archiving rule

- Archive (move to `docs/archive/`), never delete: historical reports, superseded plans,
  dated audits, and one-off execution logs.
- Delete outright only regenerable artifacts: caches, build output, coverage files.
- Record every move in the `AGENTS.md` ledger with date and time.

## 5. Engineering philosophy & clean-code policy (operational summary)

The full text is `CONSTITUTION.md`. The operational reminders, enforced here:

- **Fail closed.** Missing input or missing authority is a refusal, never a default.
- **Evidence before claims.** Published numbers carry a command, a date, and an artifact.
- **No duplicates, no temp files, one file one job, every file explains itself.**
- **Secrets never enter the tree.** `.env` is git-ignored; `.env.example` holds
  placeholders only.
- **Simple English** in code, docs, and UI, so a non-technical professional reader
  (recruiter, partner) can follow.
- **One brand mark:** the Helix Solutions logo, everywhere.
- **Nothing employer-specific.** No SOP text, ticket text, customer records or internal
  tool names from any employer go into this repository. Example workflows use invented
  names only.

## 6. Definition of done

It works; it has a test or a documented manual check; the `AGENTS.md` ledger has an
entry; the docs reflect the new reality; no temporary file was left behind; and every
published number can be re-run to reproduce itself.
