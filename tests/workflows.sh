#!/usr/bin/env bash
# The starter workflows must be valid JSON, importable, and never pre-activated.
set -euo pipefail
cd "$(dirname "$0")/.."
python3 - <<'PY'
import json, pathlib, sys
bad = 0
files = sorted(pathlib.Path("workflows").glob("*.json"))
if not files:
    print("FAIL  no workflow files found"); sys.exit(1)
for p in files:
    try:
        wf = json.loads(p.read_text())
    except Exception as e:
        print(f"FAIL  {p}: not valid JSON ({e})"); bad += 1; continue
    problems = []
    if not wf.get("name"):            problems.append("no name")
    if "nodes" not in wf:             problems.append("no nodes")
    if wf.get("active") is True:      problems.append("ships active — starter workflows must be imported, not running")
    ids = [n.get("id") for n in wf.get("nodes", [])]
    if len(ids) != len(set(ids)):     problems.append("duplicate node ids")
    if problems:
        print(f"FAIL  {p}: {', '.join(problems)}"); bad += 1
    else:
        print(f"OK    {p} ({len(wf['nodes'])} nodes, active={wf.get('active')})")
sys.exit(1 if bad else 0)
PY
