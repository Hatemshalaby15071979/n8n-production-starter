# Status at a glance

Every line names how you can check it yourself. "Partly" means it works, with a
limit written next to it. "Not yet" means do not rely on it.

| Area | Works now | Partly works | Not yet |
|---|---|---|---|
| Stack lifecycle | `docker compose up -d`, healthchecks for Postgres and n8n, restart policies — `make up && make healthz` | — | — |
| Postgres isolation | Postgres has no published port and sits on an `internal` network — `docker compose config \| grep -A2 postgres` | — | — |
| n8n exposure | Binds to `127.0.0.1` by default — `make ps` | Exposing it beyond loopback works, but nothing here terminates TLS | TLS, authentication proxy, public hostname |
| Database backup | `pg_dump` custom-format dump inside a digest manifest — `make backup && make verify-backup FILE=backups/<newest>.tar.gz` | Retention keeps the newest N archives only | Off-machine replication, encrypted archives |
| n8n data backup | The `.n8n` volume is archived into the same file | Restoring it stops and starts the `n8n` container | Live/online volume snapshot |
| Restore | Full drill in CI: dump → destroy → restore → compare row content — `.github/workflows/ci.yml`, job `roundtrip` | Local restore asks for confirmation by design (`ASSUME_YES=1` to skip) | Point-in-time recovery (needs WAL archiving) |
| Local models | Ollama starts under the `ollama` profile and is reachable only by n8n — `make up PROFILE=ollama` | Model pull is manual (`scripts/ollama-pull.sh`) | GPU passthrough, model pinning by digest |
| Secrets | `.env` is git-ignored, `make doctor` flags example values and loose permissions | `BACKUP_INCLUDE_ENV=1` can put secrets in an archive — off by default and documented | External secret store |
| Supply chain | Images come from official publishers, `no-new-privileges`, `cap_drop: ALL` on n8n | Tags are pinned in `.env` | Digest pinning, SBOM, signed images |
| Monitoring | `/healthz` and `/healthz/readiness` via `make healthz` | — | Alerts, dashboards, log shipping |

## Why the honest table

A green badge that only means "the files exist" teaches a reader to distrust every
badge. The two rows that matter for a solo operator — backup and restore — are
verified by an automated drill you can watch run, and the rows that are not ready
say so instead of being quietly dropped.
