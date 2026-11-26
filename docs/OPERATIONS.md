# Day-to-day operations

## First run

```bash
git clone https://github.com/Hatemshalaby15071979/n8n-production-starter.git
cd n8n-production-starter
cp .env.example .env && chmod 600 .env
# fill in POSTGRES_PASSWORD and N8N_ENCRYPTION_KEY
sed -i "s|^N8N_ENCRYPTION_KEY=.*|N8N_ENCRYPTION_KEY=$(openssl rand -hex 32)|" .env
make doctor
make up
make healthz
```

Open <http://localhost:5678> and create the owner account immediately — the first
account created owns the instance.

## Common tasks

| Task | Command |
|---|---|
| Start / stop everything | `make up` / `make down` |
| Watch n8n logs | `make logs` |
| Check the stack is actually alive | `make healthz` |
| Take and verify a backup | `make backup && make verify-backup FILE=$(ls -t backups/*.tar.gz \| head -1)` |
| Restore | `make restore FILE=backups/<archive>.tar.gz` |
| Open psql | `make shell-db` |
| Start local models too | `make up PROFILE=ollama && ./scripts/ollama-pull.sh` |
| See image digests | `make pin` |

## Upgrading n8n

```bash
make backup                                   # always first
# edit N8N_IMAGE in .env to the new version
docker compose pull n8n
docker compose up -d n8n
docker compose logs -f n8n                    # watch the migrations run
```

If a migration goes wrong, restore the archive you just took with the *old* image
tag in place, then work out what broke. Do not run a restore with a newer image
than the backup was taken from.

## Turning an export into a restored instance

After `make restore`, the workflows, credentials and execution history are back,
but any webhook URLs and OAuth callbacks still point wherever they pointed
before. Re-check them under **Settings → n8n API** and in each credential.

## When something is wrong

| Symptom | First thing to check |
|---|---|
| n8n restarts in a loop | `make logs` — usually `DB_POSTGRESDB_*` mismatch or a wrong `N8N_ENCRYPTION_KEY` |
| `make doctor` complains about `.env` | `chmod 600 .env`; replace example values |
| 502 / connection refused from the host | `make ps`; confirm `N8N_BIND_ADDRESS` and `N8N_PORT` |
| Credentials suddenly unreadable | The encryption key changed. Restore the key, do not re-create credentials |
| Backup file is tiny | `make verify-backup` — a dump of an empty database is small but valid |
