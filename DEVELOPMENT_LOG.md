# Development log — true timeline

This file exists because the commit list alone does not tell the whole story,
and the story it tells should be the real one.

## What actually happened

| Date (Africa/Cairo) | What was done |
|---|---|
| 2026-11-26, ~00:32 | Repository created empty on GitHub from the web UI. That single placeholder commit is why the repository starts with one commit. |
| 2026-11-27, ~01:00–02:30 | The stack in this repository was written in one working session: compose file and hardening, backup/restore scripts, docs, CI workflow, starter workflows. |

## Why the early repositories look odd

Several of this account's earlier repositories were built in short bursts and
then re-imported in a single pass, so they show a compressed commit history.
That was a mistake worth naming rather than hiding: a compressed history makes
it impossible for a reader to see when a decision was made or how the work
progressed.

Two rules follow, and they apply from now on:

1. **No backdating.** Commits carry the date they were made.
2. **Work in steps.** Each meaningful change is its own commit with its own
   reason.

Where an earlier repository's timeline cannot be reconstructed from real
history, this file records what is known instead of inventing dates.

## How this repository was built

The design decisions here are mine, as an operations practitioner who has spent
years on contact-centre floors:

- **One machine, loopback only.** Postgres is never published, n8n binds to
  `127.0.0.1`, and Ollama is only reachable over an internal network. A solo
  operator does not need an ingress surface, so none is created.
- **Secrets in one file, mode 600.** `N8N_ENCRYPTION_KEY` is treated as
  long-lived state, not configuration: losing it makes saved credentials
  unreadable, so it is documented as something to back up deliberately.
- **Backups must be provable.** A backup that has never been restored is not a
  backup, so the archive carries a manifest of SHA-256 digests and CI performs
  a real dump → destroy → restore → compare round trip.
- **Honesty over polish.** `docs/STATUS.md` lists what works, what partly works
  and what is not met, rather than a wall of green badges.

AI assistants (Claude Code and Codex) helped with: drafting documentation and
this log, scaffolding the shell scripts, writing the CI workflow, and reviewing
the compose hardening for missing flags. The architecture, the security
posture, the backup design and every claim in `docs/STATUS.md` are decisions I
made and remain responsible for. Anything a reviewer cannot reproduce from a
command in this repository should be treated as unproven.
