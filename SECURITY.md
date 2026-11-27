# Security Policy

This repository runs **n8n for one operator on a machine that operator controls**. It is
not a hardened multi-tenant platform and does not claim to be. The detailed posture —
every control and where it lives — is in [`docs/SECURITY.md`](docs/SECURITY.md); this
file is the summary and the reporting route.

## Supported versions

| Version | Supported |
| ------- | --------- |
| `v0.1.0` | Yes — a pre-release on purpose. `docs/STATUS.md` lists what is not ready. |

## What is already in place

- PostgreSQL is unreachable from outside the compose network (no published ports, an
  `internal` network).
- n8n is published on loopback only (`N8N_BIND_ADDRESS=127.0.0.1`).
- Containers run with `no-new-privileges` and `cap_drop: ALL`.
- Code nodes cannot read environment variables or n8n's own files.
- Telemetry, version notifications, the template gallery and personalisation are off.
- Execution history is bounded and log rotation is capped.
- `.env` is git-ignored; CI scans every commit and the working tree with a pinned
  gitleaks and verifies the download against a pinned SHA-256.
- `make doctor` catches unsafe settings before boot.

## Reporting a vulnerability

**Reporting contact: to be set by the owner.** There is no monitored security mailbox or
private reporting channel in this repository yet; do not send vulnerability reports to
any address guessed from this file.

Until the owner publishes a contact channel:

1. Do not open a public issue containing exploit details.
2. Do not include real credentials, customer data or personal data in any report.
3. The owner will add a private reporting channel (for example GitHub Private
   Vulnerability Reporting) and this section will name it.

## Secret handling

No credentials belong in this tree. Real values live in `.env`, which is git-ignored;
`.env.example` holds placeholders only. If you find a secret in the repository, treat it
as compromised and rotate it rather than relying on the commit being removed.
