# Changelog

All notable changes to n8n Production Starter are recorded here.
Format follows [Keep a Changelog](https://keepachangelog.com/).

This file is new as of 2026-11-27. Before it existed the release notes on the GitHub
release were the changelog and `docs/archive/DEVELOPMENT_LOG.md` carried the timeline
and the mistakes; both are still worth reading.

## 2026-11-27

### Added

- `CHANGELOG.md` — this file.
- `CONSTITUTION.md` — the owner's engineering philosophy and clean-code policy, the
  same text as in every other repository in the portfolio.
- `GOVERNANCE.md` — repo map, documentation policy, sync policy and archiving rules.
- `SECURITY.md` — the threat-model summary and vulnerability reporting; the detailed
  posture stays in `docs/SECURITY.md`.
- `scripts/check_root_docs.py` — the root-document hygiene gate from `GOVERNANCE.md`
  section 2, checked in both directions. Wired into CI, with a self-test that proves it
  fails closed.

### Changed

- `DEVELOPMENT_LOG.md` moved to `docs/archive/DEVELOPMENT_LOG.md`, and its references in
  `README.md` repointed.
- `README.md`'s Releases section no longer says there is no changelog file.

## 0.1.0 — 2026-11-27

First release: the stack, the scripts, the docs and the CI drill. Tagged on `main` once
CI was green, with release notes that say what the release does **not** claim — a
pre-release on purpose, with `docs/STATUS.md` listing what is not ready.
