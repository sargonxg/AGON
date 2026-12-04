#!/usr/bin/env bash
# Bootstrap check: compare the active Rust toolchain to rust-toolchain.toml.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

TOOLCHAIN_FILE="$ROOT/rust-toolchain.toml"
if [[ ! -f "$TOOLCHAIN_FILE" ]]; then
  echo "FAIL: missing rust-toolchain.toml at repository root."
  echo "Next: restore rust-toolchain.toml from the repository; this project pins a specific Rust channel."
  exit 1
fi

pinned_channel="$(
  sed -n 's/^[[:space:]]*channel[[:space:]]*=[[:space:]]*"\([^"]*\)".*/\1/p' "$TOOLCHAIN_FILE" | head -n1
)"
if [[ -z "${pinned_channel}" ]]; then
  echo "FAIL: could not parse channel from rust-toolchain.toml."
  echo "Next: ensure the file contains a [toolchain] channel = \"…\" entry."
  exit 1
fi

# shellcheck disable=SC2207
pinned_components=($(
  tr '\n' ' ' <"$TOOLCHAIN_FILE" | sed -n 's/.*components[[:space:]]*=[[:space:]]*\[\([^]]*\)\].*/\1/p' | tr -d '",'
))

echo "AGON toolchain doctor"
echo "repository: $ROOT"
echo "pinned channel (rust-toolchain.toml): ${pinned_channel}"
if ((${#pinned_components[@]})); then
  echo "pinned components: ${pinned_components[*]}"
else
  echo "pinned components: (none listed)"
fi
echo

have_cmd() {
  command -v "$1" >/dev/null 2>&1
}

version_matches_channel() {
  # $1 = full version line from rustc/cargo; $2 = pinned channel
  local line="$1"
  local channel="$2"
  local reported
  reported="$(printf '%s\n' "$line" | awk '{print $2; exit}')"
  [[ -n "$reported" && "$reported" == "$channel" ]]
}

fail=0

if ! have_cmd rustup; then
  echo "FAIL: rustup not found on PATH."
  echo "Next: install rustup from https://rustup.rs/ then re-run: bash scripts/doctor.sh"
  fail=1
else
  echo "OK: rustup $(rustup --version 2>/dev/null | awk '{print $2; exit}')"
fi

if ! have_cmd rustc; then
  echo "FAIL: rustc not found on PATH."
  echo "Next: rustup toolchain install ${pinned_channel}"
  fail=1
else
  rustc_version="$(rustc --version 2>/dev/null || true)"
  echo "active rustc: ${rustc_version:-unknown}"
  if ! version_matches_channel "${rustc_version}" "${pinned_channel}"; then
    echo "FAIL: active rustc does not match pinned channel ${pinned_channel}."
    echo "Next: stay in this repository so rust-toolchain.toml applies, or run:"
    echo "      rustup toolchain install ${pinned_channel}"
    if ((${#pinned_components[@]})); then
      echo "      rustup component add --toolchain ${pinned_channel} ${pinned_components[*]}"
    fi
    echo "      rustup run ${pinned_channel} rustc --version"
    fail=1
  fi
fi

if ! have_cmd cargo; then
  echo "FAIL: cargo not found on PATH."
  echo "Next: install the pinned toolchain (cargo is included): rustup toolchain install ${pinned_channel}"
  fail=1
else
  cargo_version="$(cargo --version 2>/dev/null || true)"
  echo "active cargo: ${cargo_version:-unknown}"
  if ! version_matches_channel "${cargo_version}" "${pinned_channel}"; then
    echo "FAIL: active cargo does not match pinned channel ${pinned_channel}."
    echo "Next: from this repository root, run cargo so rustup reads rust-toolchain.toml,"
    echo "      or invoke: cargo +${pinned_channel} --version"
    fail=1
  fi
fi

if have_cmd rustup && [[ "${fail}" -eq 0 ]]; then
  for component in "${pinned_components[@]}"; do
    if rustup component list --toolchain "${pinned_channel}" --installed 2>/dev/null | grep -E "^${component}([- ]|$)" >/dev/null; then
      echo "OK: component ${component} installed for ${pinned_channel}"
    else
      echo "WARN: component ${component} not reported installed for ${pinned_channel}."
      echo "Next: rustup component add --toolchain ${pinned_channel} ${component}"
      fail=1
    fi
  done
fi

# AGON links crates that need OpenSSL headers on Linux hosts.
if have_cmd pkg-config; then
  if pkg-config --exists openssl 2>/dev/null; then
    echo "OK: pkg-config finds openssl ($(pkg-config --modversion openssl 2>/dev/null || echo unknown))"
  else
    echo "WARN: pkg-config cannot find openssl (needed for some AGON crates on Linux)."
    echo "Next: install OpenSSL development headers, e.g. sudo apt-get install -y pkg-config libssl-dev"
    fail=1
  fi
else
  echo "WARN: pkg-config not found; OpenSSL discovery for native builds may fail."
  echo "Next: install pkg-config and libssl-dev (Debian/Ubuntu) before cargo test --workspace."
  fail=1
fi

echo
if [[ "${fail}" -ne 0 ]]; then
  echo "Doctor result: FAIL"
  echo "After fixing the items above, re-run: bash scripts/doctor.sh"
  echo "Then: cargo test --workspace"
  exit 1
fi

echo "Doctor result: OK"
echo "Next: cargo test --workspace"
echo "Optional: cargo run -p aco-server --bin agon-server"
exit 0
