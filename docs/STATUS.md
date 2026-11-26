# Status at a glance

Every line names how you can check it yourself. "Partly" means it works, with a
limit written next to it. "Not yet" means do not rely on it.

Applies to release [`v0.1.0`](https://github.com/Hatemshalaby15071979/n8n-production-starter/releases/tag/v0.1.0).
The compose rows below are enforced by `./tests/compose-config.sh`, which parses
the config Compose renders and asserts 19 guarantees; the restore row is enforced
by `./tests/roundtrip.sh`. Both run in CI on every push.

| Area | Works now | Partly works | Not yet |
|---|---|---|---|
| Verification | CI parses the rendered compose config and asserts 19 named guarantees — `./tests/compose-config.sh` | The backup drill runs in CI as well, on every push | Nothing here runs on a schedule outside CI |
| Stack lifecycle | `docker compose up -d`, healthchecks for Postgres and n8n, restart policies — `make up && make healthz` | — | — |
| Postgres isolation | Postgres has no published port and sits on an `internal` network — `./tests/compose-config.sh` (checks 12 to 15) | — | — |
| n8n exposure | Published on the host's loopback address only — `make ps` | Exposing it beyond loopback works, but nothing here terminates TLS | TLS, authentication proxy, public hostname |
| Database backup | `pg_dump` custom-format dump inside a digest manifest — `make backup && make verify-backup FILE=backups/<newest>.tar.gz` | Retention keeps the newest N archives only | Off-machine replication, encrypted archives |
| n8n data backup | The `.n8n` volume is archived into the same file | Restoring it stops and starts the `n8n` container | Live/online volume snapshot |
| Restore | Full drill in CI, green: dump → destroy → restore → compare row content, checksum identical either side — `.github/workflows/ci.yml`, job `roundtrip`; the archive it produced is kept as an artifact | Local restore asks for confirmation by design (`ASSUME_YES=1` to skip) | Point-in-time recovery (needs WAL archiving) |
| Local models | Ollama starts under the `ollama` profile and is reachable only by n8n — `make up PROFILE=ollama` | Model pull is manual (`scripts/ollama-pull.sh`) | GPU passthrough, model pinning by digest |
| Secrets | `.env` is git-ignored, `make doctor` flags example values and loose permissions | `BACKUP_INCLUDE_ENV=1` can put secrets in an archive — off by default and documented | External secret store |
| Supply chain | Images come from official publishers, `no-new-privileges`, `cap_drop: ALL` on n8n; no image floats on `latest` — `./tests/compose-config.sh` (checks 4 to 7, 19) | Tags are pinned in `.env` (n8n 2.50.2, ollama 0.40.18, postgres 16-alpine) and `make pin` prints the resolved digests | Digest pinning, SBOM, signed images |
| Monitoring | `/healthz` and `/healthz/readiness` via `make healthz` | — | Alerts, dashboards, log shipping |

## Why the honest table

A green badge that only means "the files exist" teaches a reader to distrust every
badge. The two rows that matter for a solo operator — backup and restore — are
verified by an automated drill you can watch run, and the rows that are not ready
say so instead of being quietly dropped.
