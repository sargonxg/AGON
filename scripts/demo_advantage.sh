#!/usr/bin/env bash
# Doctor + focused evidence-integrity demo for TACITUS / policy-engineer inspection.
# Usage: bash scripts/demo_advantage.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

echo "=== AGON demo_advantage ==="
echo "repository: $ROOT"
echo

bash scripts/doctor.sh
echo

echo "Focused test: evidence CLI rejects a forged display quote…"
cargo test --locked -p aco-cli --test evidence_cli -- --nocapture
echo

TEXT="examples/evidence-check/canonical.txt"
GOOD="examples/evidence-check/span.json"
BAD="examples/evidence-check/altered-span.json"

echo "Exact match on committed drafting exercise…"
GOOD_JSON="$(cargo run --locked -p aco-cli -- verify-evidence --text "$TEXT" --span "$GOOD")"
echo "$GOOD_JSON"
echo "$GOOD_JSON" | grep -q '"exact": *true'

echo
echo "Altered quotation with retained hash must fail (exit 2)…"
set +e
BAD_JSON="$(cargo run --locked -p aco-cli -- verify-evidence --text "$TEXT" --span "$BAD" 2>/dev/null)"
BAD_STATUS=$?
set -e
echo "$BAD_JSON"
if [[ "$BAD_STATUS" -ne 2 ]]; then
  echo "FAIL: expected exit 2 for altered span, got $BAD_STATUS"
  exit 1
fi
echo "$BAD_JSON" | grep -q '"exact": *false'

echo
echo "=== success receipt ==="
echo "ok=true"
echo "advantage=source-span verification: exact quotes pass; forged display quotes fail"
echo "exact_fixture=$GOOD"
echo "forged_fixture=$BAD"
echo "docs=docs/evidence-verification.md"
echo "docs_path=$ROOT/docs/evidence-verification.md"
echo "fixtures_readme=examples/evidence-check/README.md"
echo "next: cargo test --workspace  # fuller suite when time allows"
exit 0
