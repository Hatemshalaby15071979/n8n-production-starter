#!/usr/bin/env bash
# Check an archive against the digests recorded in its own manifest.
#   ./scripts/verify-backup.sh backups/n8n-20261127T010000Z.tar.gz
set -euo pipefail
# shellcheck source=lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

ARCHIVE="${1:-}"; [[ -n "$ARCHIVE" ]] || die "usage: verify-backup.sh <archive.tar.gz>"
[[ -f "$ARCHIVE" ]] || die "no such archive: $ARCHIVE"

WORK="$(mktemp -d)"; trap 'rm -rf "$WORK"' EXIT
tar xzf "$ARCHIVE" -C "$WORK" || die "archive is not readable (truncated or not a tar.gz)"
[[ -f "$WORK/manifest.json" ]] || die "archive has no manifest.json — cannot verify"

python3 - "$WORK" <<'PY'
import hashlib, json, os, sys
work = sys.argv[1]
man = json.load(open(os.path.join(work, "manifest.json")))
bad = 0
for f in man.get("files", []):
    p = os.path.join(work, f["path"])
    if not os.path.exists(p):
        print("MISSING", f["path"]); bad += 1; continue
    h = hashlib.sha256(open(p, "rb").read()).hexdigest()
    ok = (h == f["sha256"]) and (os.path.getsize(p) == f["bytes"])
    print(("OK      " if ok else "MISMATCH"), f["path"], h[:12])
    bad += 0 if ok else 1
print("manifest created_at:", man.get("created_at"), "| files:", len(man.get("files", [])))
sys.exit(1 if bad else 0)
PY
log "archive verified against its manifest"
