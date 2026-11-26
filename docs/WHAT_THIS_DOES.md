# What this does, in plain words

**Who this is for.** One person running automations for their own work. Not a
team, not a company, not a SaaS product.

**What it is.** A way to run n8n — the tool that connects apps together and runs
workflows on a schedule or when something happens — on a machine you own,
together with the database that keeps its data and, if you want it, a local AI
model. Everything sits in three containers on one machine, managed by a single
file.

**What problem it solves.** The easy way to try n8n is a managed service: your
workflow data, your credentials and your customer data live on someone else's
computer. The usual alternative is a folder of instructions that half works. This
repository is the third option: one `docker-compose.yml` with the hardening, the
backups and the checks already written down, so the machine can be rebuilt from
scratch on a bad day.

**What works today**

- Starting, stopping and checking the stack (`make up`, `make healthz`).
- Backing up Postgres and the n8n data folder into one archive with digests
  (`make backup`), verifying that archive (`make verify-backup`) and restoring it
  (`make restore`).
- A pre-flight check that refuses obviously unsafe settings (`make doctor`).
- CI on every push: shell lint, compose validation, a real backup → destroy →
  restore → compare drill, and a secret scan.

**What is not there yet**

- No TLS. n8n listens on loopback only, so this is fine on a laptop but you
  should not open it to the internet as it stands.
- No automatic off-machine copy of the backups. They land in `./backups` on the
  same disk, which protects against mistakes, not against a dead disk.
- Images are referenced by tag, not by digest.

`docs/STATUS.md` says the same thing as a table, with the command that shows each
line.
