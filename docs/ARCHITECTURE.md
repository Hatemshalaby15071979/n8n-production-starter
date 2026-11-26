# Architecture

Three containers on one machine, one compose file, no ingress.

```
            host loopback (127.0.0.1:5678)
                        |
                        v
   +------------------------------------------+
   |  n8n            frontend + backend nets  |
   |  volumes: n8n-data, ./workflows (ro)     |
   +------------------------------------------+
             |                        |
   backend (internal)          backend (internal)
             v                        v
   +-------------------+    +----------------------+
   |  postgres:16      |    |  ollama (profile)    |
   |  volume: pg-data  |    |  volume: ollama-models|
   |  no published port|    |  no published port   |
   +-------------------+    +----------------------+
```

## Choices worth defending

**Postgres, not SQLite.** n8n can run on SQLite, and for a handful of workflows it
is fine. It is not fine the moment a workflow matters: SQLite gives you a single
file that cannot be backed up consistently while it is being written, and no
standard restore tool. Postgres costs one more container and gives a real dump
format.

**Postgres on an internal network with no published port.** The only thing that
can reach the database is n8n. There is no password guessing surface from the
host, from another container, or from the network.

**Ollama behind a profile.** Local models are a 4–8 GB download and an idle RAM
cost. `docker compose --profile ollama up -d` starts them when wanted; the
default stack stays small.

**n8n binds to loopback.** The container listens on `0.0.0.0` internally (it must,
to be reachable across the compose network) but the host publishes it on
`127.0.0.1`. `N8N_BIND_ADDRESS` is the single line that changes that, and
`make doctor` refuses to call the setup safe if you expose it without
`N8N_SECURE_COOKIE=true`.

**Workflows mounted read-only.** `./workflows` is mounted at `/workflows:ro` so
the starter workflows in this repository can be imported but not silently
overwritten by the running instance.

## Data that matters and where it lives

| Data | Where | Backed up |
|---|---|---|
| Workflows, executions, credentials | Postgres volume | Yes, `pg_dump` |
| n8n encryption key, instance settings, binary data | `n8n-data` volume and `.env` | Volume yes; key yes when `BACKUP_INCLUDE_ENV=1` |
| Local model weights | `ollama-models` volume | No — re-pulled, they are public downloads |
| Backups | `./backups` on the same disk | No — copy them off the machine |

`N8N_ENCRYPTION_KEY` is the one secret whose loss is unrecoverable: every stored
credential is encrypted with it. Treat it as data, not as configuration, and keep
it somewhere other than the machine that runs the stack.
