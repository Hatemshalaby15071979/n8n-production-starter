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

## [2026-11-27 05:24 EET] — sami (OpenMausBot), owner-authorised governance landing

STATUS: SIGN-OUT (landing complete)

Task: Bring this repository onto the portfolio governance standard. Done.

Touched: `CHANGELOG.md`, `CONSTITUTION.md` (md5 `7b3339292cb98b1e1fe67b768ab1d79d`, the portfolio text), `GOVERNANCE.md`, `SECURITY.md`, `scripts/check_root_docs.py` (md5 `35fc37ab16ff4461a33d4e2dcaedb7bf`) — all new; `DEVELOPMENT_LOG.md` → `docs/archive/DEVELOPMENT_LOG.md` with its two references in `README.md` repointed; `README.md`'s Releases sentence corrected; `.github/workflows/ci.yml` (one new `governance` job); this ledger (a heading plus sign-in and sign-out). Nothing deleted.

Why: The working notes in `AGENTS.md` were already disciplined, but the repository had no portfolio constitution, no written policy for the root, no changelog and no root security policy — and the README asserted the changelog's absence as if deliberate. That assertion read as documentation drift rather than an owner decision (the same README says AI assistants drafted the documentation), so the standard's file was added and the sentence corrected, rather than leaving the README contradicting the tree. `SECURITY.md` at the root is a summary that points at the real posture in `docs/SECURITY.md`; it does not replace it.

Verification: `scripts/check_root_docs.py` → "OK — n8n-production-starter/ holds only the GOVERNANCE.md section 2 set" (7 table rows, 7 allowed root documents); `--self-test` → 7/7 cases behaved. The `governance` job parses as valid YAML (jobs: `lint`, `roundtrip`, `secret-scan`, `governance`). The lint job's own checks were re-run by hand: `bash -n` over `scripts/*.sh` and `tests/*.sh` clean, `compile()` over `tests/*.py` reports "python: compiles", and the new `scripts/check_root_docs.py` compiles too. No dangling `DEVELOPMENT_LOG.md` link remains anywhere in the repository.

Left undone: the compose-render and round-trip steps of the lint and roundtrip jobs need Docker, which this workspace does not have, so they were not re-run here — they run in CI. The secret scan will now see the new documents for the first time; they contain no credentials, and CI is the record. CI on `426d54b` and the sign-out commit is the record of the same steps on a clean runner.

Sensitive: `git push origin main` (owner's instruction in chat, 2026-11-27). No force push, no history rewrite, no secrets.

## [2026-12-09 00:35 EET] — Seaglass Alpha Free
STATUS: PHASE-END (safe canonical masthead alignment; session may continue)

Task: Workspace-wide shared README/logo/brand alignment; insert `*by Helix Solutions*`
under README title; preserve canonical logo; no other project-specific invariant touched.
Touched: `README.md`; `AGENTS.md`. Canonical logo already present + unchanged. No house-
section rewriting. No secrets. Applied in clean temporary remote-default clone
`/tmp/opencode/workspace-sync-all/n8n-production-starter`, branch `sync-check`; pushed
`HEAD:main`, not force. Original `*An independent project by Hatem Shalaby...*` retained;
this adds Helix Solutions masthead branding, not a claim employer/client.
Why: canonical `Repos_Readmes/governance-canonical/README-STYLE.md`; one logo; `by Helix
Solutions`; matching house style. Remaining P3 section conflicts parked in workspace
`agents.md`.
Verification: `python3 scripts/check_root_docs.py`; `--self-test`; `git diff --check`;
inspect diff; readme-sync verify; `git rev-parse HEAD origin/main`. Hosted CI verified for
prior remote matching, not assumed for this commit; result recorded in workspace agents if
obtained. No production claim.
