<div align="center">

<img src="https://raw.githubusercontent.com/Hatemshalaby15071979/Helix-Solutions/main/assets/helix-solutions-logo.png" alt="Helix Solutions" width="72" height="72" style="margin-bottom:0.5rem">

# n8n Production Starter


*by Helix Solutions*

[![ci](https://github.com/Hatemshalaby15071979/n8n-production-starter/actions/workflows/ci.yml/badge.svg)](https://github.com/Hatemshalaby15071979/n8n-production-starter/actions/workflows/ci.yml)
![licence](https://img.shields.io/badge/licence-MIT-blue)
![runs on](https://img.shields.io/badge/runs%20on-one%20machine-informational)
![images](https://img.shields.io/badge/images-tag%20pinned%2C%20not%20digest%20pinned-yellow)
[![release](https://img.shields.io/github/v/release/Hatemshalaby15071979/n8n-production-starter?include_prereleases&label=release&color=blue)](https://github.com/Hatemshalaby15071979/n8n-production-starter/releases)

*An independent project by Hatem Shalaby, an independent developer.*

</div>

A hardened way to run **n8n** on a machine you own: n8n, PostgreSQL and an
optional local model, in one `docker-compose.yml`, with backups that are proven by
a restore rather than assumed.

It is built for one person running their own automations — no team, no client, no
cloud dependency, and nothing in it that needs a support contract.



<!-- badges:start -->

[![CI](https://github.com/Hatemshalaby15071979/n8n-production-starter/actions/workflows/ci.yml/badge.svg)](https://github.com/Hatemshalaby15071979/n8n-production-starter/actions)
![licence](https://img.shields.io/badge/licence-MIT-blue)
[![last commit](https://img.shields.io/github/last-commit/Hatemshalaby15071979/n8n-production-starter)](https://github.com/Hatemshalaby15071979/n8n-production-starter/commits/main)
![status](https://img.shields.io/badge/ci-success-brightgreen?label=success%20(2026-12-09))

*Measured 2026-12-10 — CI **success**; head `9600621` (2026-12-09); Shell.*

<!-- No static test or coverage count is shown here: a frozen
     number decays silently. Run the suite for a current figure;
     the CI badge above is the live status. -->
<!-- badges:end -->

## What this is and why it's here

A hardened, self-hosted n8n + PostgreSQL stack for your own machine, with a
backup and restore path that is proven, not assumed — CI runs the same
dump → destroy → restore → compare drill a person runs, on every push.

It starts from the operations layer, because that is where self-hosted
automation usually fails later: secrets, exposure, backup verification and
clean restores. Each one here is a command you can run yourself and watch
pass or fail — `make doctor`, `make healthz`, `make verify-backup`.

## Status at a glance

Honest and short. The full table with the command that proves each line is in
[`docs/STATUS.md`](docs/STATUS.md).

| | |
|---|---|
| **Works now** | `make up` / `make healthz` start and check the stack; `make backup`, `make verify-backup`, `make restore` move the whole instance in and out of one verified archive; `make doctor` refuses unsafe settings before boot |
| **Partly works** | n8n binds to loopback only — exposing it works, but nothing here terminates TLS; backups land on the same disk unless you copy them elsewhere; images are pinned by tag, not digest |
| **Not yet** | TLS and a reverse proxy; off-machine replication; point-in-time recovery; GPU passthrough for local models |

The backup and restore claim is not a promise — CI runs the same drill a person
runs (dump → destroy → restore → compare) on every push, and uploads the archive
it produced so the result can be inspected.

## Quickstart

```bash
git clone https://github.com/Hatemshalaby15071979/n8n-production-starter.git
cd n8n-production-starter
cp .env.example .env && chmod 600 .env

# fill in POSTGRES_PASSWORD, then generate the encryption key:
sed -i "s|^N8N_ENCRYPTION_KEY=.*|N8N_ENCRYPTION_KEY=$(openssl rand -hex 32)|" .env

make doctor        # pre-flight: permissions, secrets, config, exposure
make up            # start n8n + postgres
make healthz       # liveness + readiness + database
```

Then open <http://localhost:5678> and **create the owner account immediately** —
the first account created owns the instance.

First backup, before you have anything worth losing:

```bash
make backup
make verify-backup FILE=$(ls -t backups/*.tar.gz | head -1)
```

## What is in the box

| Path | What it is |
|---|---|
| `docker-compose.yml` | n8n + PostgreSQL + optional Ollama, with healthchecks, restart policies, dropped capabilities and an internal-only database network; images pinned in `.env.example` to n8n 2.50.2, postgres 16-alpine and ollama 0.40.18 |
| `.env.example` | Every setting with a plain-language comment; secrets are placeholders |
| `scripts/` | `backup.sh`, `restore.sh`, `verify-backup.sh`, `doctor.sh`, `healthcheck.sh`, `ollama-pull.sh` |
| `docs/` | [`WHAT_THIS_DOES.md`](docs/WHAT_THIS_DOES.md) for non-engineers, [`STATUS.md`](docs/STATUS.md), [`ARCHITECTURE.md`](docs/ARCHITECTURE.md), [`SECURITY.md`](docs/SECURITY.md), [`BACKUP_AND_RESTORE.md`](docs/BACKUP_AND_RESTORE.md), [`OPERATIONS.md`](docs/OPERATIONS.md) |
| `workflows/` | Two starter n8n workflows (a stalled-execution watch and a backup reminder). Import them by hand; they ship inactive |
| `tests/` | `compose-config.sh` with `compose-guarantees.py` — 19 assertions parsed out of the rendered config, not grepped — the workflow checks, and the backup/restore round trip |
| `.github/workflows/ci.yml` | Lint, the 19 compose guarantees, the backup/restore drill, and a full-history secret scan |

## The guarantees, and why

- **PostgreSQL, not SQLite.** A single file cannot be dumped consistently while it
  is being written. A real dump format and a real restore tool are worth one more
  container.
- **The database has no published port** and sits on an `internal` network. The
  only thing that reaches it is n8n.
- **n8n is published on the host's loopback address only.** Inside the container
  it listens on every interface, and the only way in is the `127.0.0.1:5678`
  mapping. Remote access means putting TLS in front of it; `make doctor` refuses
  to call the setup safe if you expose it without setting
  `N8N_SECURE_COOKIE=true`.
- **Backups carry digests.** Every archive holds a `manifest.json` with the
  SHA-256 of each payload file, plus a digest of the archive itself. `make
  verify-backup` detects a truncated copy before you find out during a restore.
- **Telemetry is off.** No diagnostics, no version pings, no template gallery, and
  nodes cannot read n8n's own environment or files.
- **Nothing employer-specific.** The example workflows use invented data. There is
  no SOP text, ticket text or customer record anywhere in this repository.

## How this was built

I am an operations practitioner, not a full-time developer: twenty-eight years on
contact-centre floors, the last several building governed, local-first tooling for
operations teams. This repository is my own infrastructure, and the decisions in
it are mine — the loopback-only exposure default, treating
`N8N_ENCRYPTION_KEY` as data rather than configuration, proving backups with a
restore drill in CI, and keeping a status table that names what is not ready.

AI assistants (Claude Code and Codex) helped: drafting the documentation,
scaffolding the shell scripts, writing the GitHub Actions workflow, and reviewing
the compose hardening for missing flags. They did not make the design decisions,
and anything here that cannot be reproduced from a command in this repository
should be treated as unproven.

[`docs/archive/DEVELOPMENT_LOG.md`](docs/archive/DEVELOPMENT_LOG.md) records when this was actually built
and explains why several of this account's older repositories show a compressed
commit history.

## Releases

| Version | What it is | Notes |
|---|---|---|
| [`v0.1.0`](https://github.com/Hatemshalaby15071979/n8n-production-starter/releases/tag/v0.1.0) | First release: the stack, the scripts, the docs and the CI drill | A pre-release on purpose — [`docs/STATUS.md`](docs/STATUS.md) lists what is not ready |

A release is tagged from `main` once CI is green, and its notes say what the
release does not claim. `CHANGELOG.md` is the changelog; the release notes keep
their own account of what each release does not claim, and
[`docs/archive/DEVELOPMENT_LOG.md`](docs/archive/DEVELOPMENT_LOG.md) carries the timeline and the mistakes.

## Requirements

- Docker Engine with the Compose v2 plugin (`docker compose version`)
- An x86-64 machine for the default images; ARM works for Postgres and n8n but the
  local-model path is untested there
- `openssl`, `curl`, `tar`. `python3` is used by the archive verifier and by CI

## Licence

MIT — see [`LICENSE`](LICENSE).
