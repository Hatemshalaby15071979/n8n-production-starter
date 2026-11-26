# Security posture

Written for a single-operator install on a machine the operator controls. It is
not a hardened multi-tenant platform and does not claim to be.

## What is in place

| Control | Where |
|---|---|
| Database unreachable from outside the compose network | `docker-compose.yml`, postgres has no `ports:` and joins an `internal` network |
| n8n published on loopback only | `N8N_BIND_ADDRESS=127.0.0.1` in `.env.example` |
| No new privileges inside containers | `security_opt: no-new-privileges:true` |
| n8n cannot gain Linux capabilities | `cap_drop: ALL` |
| Environment variables not exposed to Code nodes | `N8N_BLOCK_ENV_ACCESS_IN_NODE=true` |
| No file access from nodes to n8n's own files | `N8N_BLOCK_FILE_ACCESS_TO_N8N_FILES=true` |
| No telemetry, no version pings, no template gallery | `N8N_DIAGNOSTICS_ENABLED`, `N8N_VERSION_NOTIFICATIONS_ENABLED`, `N8N_TEMPLATES_ENABLED`, `N8N_PERSONALIZATION_ENABLED` all `false` |
| Execution history bounded | `EXECUTIONS_DATA_PRUNE=true` with `EXECUTIONS_DATA_MAX_AGE` |
| Log rotation | json-file driver capped at 10 MB × 3 per container |
| Secrets not in git | `.gitignore` excludes `.env`; CI scans every commit and the working tree with gitleaks 8.30.1 |
| Unsafe settings caught before boot | `make doctor` |

## What is deliberately not here

**No TLS.** Terminating TLS inside this compose file would mean shipping
certificates and a renewal story, and doing that badly is worse than not doing it.
If you need remote access, put n8n behind a reverse proxy (Caddy, or Tailscale)
and set `N8N_PROTOCOL=https`, `N8N_SECURE_COOKIE=true` and `WEBHOOK_URL`
together — `make doctor` checks that combination.

**No intrusion detection, no log shipping, no alerting.** Out of scope for a
single-operator laptop install.

**No authentication in front of the editor.** n8n's own user management does
that. Create the owner account on first start and do not skip it.

## Images

Images are referenced by tag from `.env` and therefore resolve to whatever that
tag points at today. `make pin` prints the digests a tag currently resolves to;
digest pinning, an SBOM and signature verification are listed as not-yet in
`docs/STATUS.md` rather than being implied.

## Reporting a problem

Open an issue. There is no bug bounty, no SLA, and no security contact address
beyond the repository.
