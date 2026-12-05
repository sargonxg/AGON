# Advantage: AGON for a policy engineer

**What you get:** conflict-bearing text (transcripts, minutes, correspondence, drafting notes) as typed, reviewable objects — actors, claims, interests, constraints, commitments, contradictions — each tied back to exact source spans rather than a fluent but unanchored summary.

**Concrete inspectable win today:** evidence-span verification. A model- or pipeline-supplied quotation can be checked against canonical source text; an altered display quote that keeps a retained hash fails. That is quotation integrity for review, not semantic truth or legal approval.

**What you do not get:** a finished mediation/legal product, proven pattern accuracy, or autonomous decisions. Perception and pattern modules remain experimental.

## Verify in under 10 minutes

```sh
bash scripts/doctor.sh
bash scripts/demo_advantage.sh
```

The demo script:

1. Confirms the pinned Rust toolchain (+ OpenSSL on Linux)
2. Runs the focused `aco-cli` evidence test
3. Verifies `examples/evidence-check/span.json` as exact
4. Shows `examples/evidence-check/altered-span.json` exits `2` with `exact: false`

Manual one-liners (same fixtures):

```sh
cargo run --locked -p aco-cli -- verify-evidence \
  --text examples/evidence-check/canonical.txt \
  --span examples/evidence-check/span.json
```

Fixture notes: [examples/evidence-check/README.md](../examples/evidence-check/README.md).

See also: [TOUR.md](TOUR.md), [evidence-verification.md](evidence-verification.md), [DEMO_RECIPES.md](DEMO_RECIPES.md).
