# Development log — true timeline

This file exists because the commit list alone does not tell the whole story,
and the story it tells should be the real one.

## What actually happened

| Date (Africa/Cairo) | What was done |
|---|---|
| 2026-11-26, ~00:32 | Repository created empty on GitHub from the web UI. That single placeholder commit is why the repository starts with one commit. |
| 2026-11-27, ~00:52–00:57 | The stack was written in one working session and committed as five separate commits: compose and hardening, backup and restore scripts, docs, CI workflow, starter workflows. |
| 2026-11-27, ~01:21 | Pushed to `main` on GitHub (the repository had been created empty, so this was its first history). Repository description set. Release `v0.1.0` cut — but its tag pointed at the commit of the failed first run, and the repository topics did not persist. Both were corrected later the same morning. |
| 2026-11-27, ~01:29 | The first CI run came back red, and the drill was skipped because lint failed before it. Repaired — see the section below. |
| 2026-11-27, ~01:32 | With lint passing, the drill ran for real for the first time and found two bugs in the drill itself. Fixed. |
| 2026-11-27, ~01:33 | Run 3 is green: the dump and the restored dump carry the same checksum, and the archive it produced is kept as an artifact. |
| 2026-11-27, ~01:34 | Repository topics set, and `v0.1.0` re-cut so its tag points at a commit whose CI run is green. |
| 2026-11-27, ~01:36 | Brand header added to the README, matching the other repositories in the portfolio. |
| 2026-11-27, ~01:40 | A later run failed on a transient `504` from the gitleaks release host, which left the binary missing. The download is now retried and checked against a pinned SHA-256. |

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

## What the first CI run found

The first run on `main` failed, and the honest summary is that the more
embarrassing failures were in my checks rather than in the stack:

- **Two compose assertions could never have passed.** `tests/compose-config.sh`
  grepped the rendered config for `127.0.0.1:5678:5678` and for
  `cap_drop:(\s*\n\s*-)?\s*ALL`. Compose renders a port as a
  `host_ip`/`target`/`published` block and a capability list as its own block,
  and a line-based grep cannot match across lines or against a form that is
  never produced. The compose file was correct throughout; the check was wrong,
  which is worse, because a check that cannot pass is a check nobody trusts.
  The guarantees are now 19 assertions parsed out of the rendered config
  (`tests/compose-guarantees.py`), and every one of them was re-run against a
  deliberately broken stack — loopback changed to `0.0.0.0`, `cap_drop` removed,
  a port added to Postgres, an image moved to `latest` — to prove each assertion
  fails when its property is gone.
- **The secret scan never ran.** `gitleaks-action` derives its commit range from
  the push event, and on a first push that range became `0845fac^..875cdcb`.
  `^` on a commit that has no parent is invalid, git fails, and gitleaks reports
  it as `stderr is not empty` and exits non-zero — a failure that looks like a
  finding and was not. The scan now installs a pinned gitleaks (8.30.1) and
  scans every commit plus the working tree, keeping its reports as artefacts.
- **Two images floated on `latest`.** n8n and ollama defaulted to `:latest`
  while the README badge claimed images were tag-pinned. They are pinned to
  n8n 2.50.2 and ollama 0.40.18, both taken from the publisher's published tag
  list, with `.env` still able to override them.
- **The actions were running on a deprecated runtime.** `checkout` moved from v4
  to v7 and `upload-artifact` from v4 to v7, which clears the Node 20
  deprecation warning GitHub raised on the run.

- **The drill was broken in two ways, and nobody had noticed because it never
  ran.** It was skipped on the first run (the lint job failed before it), so its
  first real execution was also its first bug report: the readiness check
  accepted the temporary Postgres server that the image runs while it
  initialises and then shuts down, so the script printed `ready after 2s` and
  failed on the very next line; and `restore.sh` ended with an unconditional
  `compose start n8n`, which is an error when the stack was started with
  postgres alone. The drill now waits for the container's own healthcheck and
  then requires `pg_isready` to answer, and only restarts n8n if that container
  exists. Run 3 passes in 33 seconds with the checksum before and after the
  destroy identical.

## What later runs found

- **A `504` from the release host failed the secret scan.** The install step
  fetched the gitleaks tarball with no retry, GitHub's release download host
  answered `504`, and the following step died with `./gitleaks: No such file or
  directory` (exit 127) — a network blip reported as a build failure, with no
  scan performed either way. The download now retries, and the tarball is
  checked against a SHA-256 pinned in the workflow and taken from the release's
  own checksums file. A retry alone would have hidden the outage; the hash is
  what makes the step mean something, because a download that is not verified
  is not evidence that the tool that ran was gitleaks.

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
