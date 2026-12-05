# Evidence-check fixtures

Minimal drafting-exercise inputs for `aco-cli verify-evidence`.

| File | Role |
| --- | --- |
| `canonical.txt` | Exact source text under inspection |
| `span.json` | Exact quotation + hash (must exit 0, `"exact": true`) |
| `altered-span.json` | Same retained hash, altered display quote (must exit 2, `"exact": false`) |
| `exact-result.json` / `altered-result.json` | Committed CLI outputs for comparison |

Run:

```sh
cargo run --locked -p aco-cli -- verify-evidence \
  --text examples/evidence-check/canonical.txt \
  --span examples/evidence-check/span.json
```

Full narrative: [docs/evidence-verification.md](../../docs/evidence-verification.md).
One-button path: `bash scripts/demo_advantage.sh` (also runs `scripts/doctor.sh`).
