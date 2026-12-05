# Tour: Source-grounded conflict perception research system

Verified orientation path for engineers. This repository pins Rust via `rust-toolchain.toml` (currently 1.95.0). Install that toolchain before the build commands below.

## 1. Clone and enter

```sh
git clone https://github.com/sargonxg/AGON.git
cd AGON
```

## 2. Read the contract first

- `README.md` — purpose, boundaries, and non-claims
- `CITATION.cff` — how to cite
- `SECURITY.md` / `SUPPORT.md` — reporting paths

## 3. Check the pinned toolchain

```sh
bash scripts/doctor.sh
```

`scripts/doctor.sh` compares active `rustc`/`cargo` (and listed components) to `rust-toolchain.toml`, and on Linux also checks for OpenSSL via `pkg-config`. Follow its next-step lines before building.

## 4. Build/test when the pinned toolchain is available

```sh
rustup show
cargo test --workspace
```

If `rustup` cannot install the pinned toolchain in your environment, treat that as an environment constraint, not a repository defect. Prefer CI once Actions is intentionally enabled for publish-safe workflows.

## 5. Policy-engineer advantage (<10 minutes)

```sh
bash scripts/demo_advantage.sh
```

Runs doctor, the focused evidence CLI test, and the committed exact/forged quotation fixtures. Read [ADVANTAGE.md](ADVANTAGE.md) for the inspectable win (source-span integrity).

## 6. What to inspect next

Use the README architecture/docs index. Do not treat example outputs as production-ready conclusions without review receipts where the project defines them.
