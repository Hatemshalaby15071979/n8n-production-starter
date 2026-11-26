# Backup and restore

The claim this repository makes is narrow and testable: **a backup that has never
been restored is not a backup**, so every backup carries digests and CI performs a
real dump → destroy → restore → compare drill on each push.

## What a backup contains

`make backup` writes one file: `backups/n8n-<UTC stamp>.tar.gz`.

```
manifest.json          created_at, database name, mode, per-file sha256 and byte count
postgres.dump          pg_dump custom format (-Fc) of the n8n database
n8n-data.tar.gz        the .n8n volume: instance settings, binary data
env                    only with --include-env (off by default — it holds secrets)
```

Alongside it: `n8n-<stamp>.tar.gz.sha256`, a digest of the archive itself, so a
truncated upload is detectable before extraction.

```bash
make backup                                  # -> backups/n8n-20261127T010203Z.tar.gz
make verify-backup FILE=backups/n8n-2026….tar.gz
```

`verify-backup.sh` reads the manifest and re-hashes each payload file inside the
archive. If the file was truncated in transit, it says `MISMATCH` and exits 1.

## Restoring

```bash
make restore FILE=backups/n8n-20261127T010203Z.tar.gz
```

The restore:

1. verifies the archive against its own manifest (and refuses if it fails),
2. asks for the word `restore` unless `ASSUME_YES=1`,
3. runs `pg_restore --clean --if-exists`, so tables absent from the archive are
   dropped — a restore replaces the database, it does not merge into it,
4. stops `n8n`, rewrites the `.n8n` volume, starts `n8n` again.

`--db-only` skips step 4 when you only need the database back.

## The drill CI runs

`tests/roundtrip.sh` is the same script a person runs. It:

1. writes a throwaway `.env` and starts only the `postgres` service,
2. seeds a table with known rows and records a checksum,
3. runs `backup.sh`,
4. drops the table and asserts the checksum is now wrong,
5. runs `restore.sh` with `ASSUME_YES=1`,
6. re-computes the checksum and asserts it matches,
7. also exercises the volume path: writes a sentinel file into the `n8n-data`
   volume, archives and restores it, and asserts the sentinel is back.

If step 6 or 7 fails, the job fails. The archive is uploaded as a CI artefact so
the result can be inspected instead of trusted.

## What this does not protect you from

- A dead disk: the archives live in `./backups` on the same machine. Copy them
  somewhere else — `rsync`, a NAS, or an object store — on a schedule you check.
- Someone who has your `.env`: with `BACKUP_INCLUDE_ENV=1` the archive contains
  the database password and the encryption key.
- A restore into a *newer* n8n version: migrations run forward, not backward.
  Restore into the version that made the backup, then upgrade.

## Tested versions

The round trip is asserted in CI on every push to `main`, on the architecture the
runner provides. It is not asserted on ARM, on Windows, or on a machine with
different Docker settings. Run `make restore` yourself before you need it.
