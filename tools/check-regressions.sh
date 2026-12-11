#!/usr/bin/env bash
# Unsigned Linux regression checks, shared by local development and PR CI.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

suite="${1:-all}"
case "$suite" in
  all|flutter|core|vendored|kotlin|helper) ;;
  *) echo "Usage: $0 [all|flutter|core|vendored|kotlin|helper]" >&2; exit 2 ;;
esac

# Private-identifier leak gate: generic pattern classes only, runs in both
# required checks. Image OCR for changed screenshots runs in CI with --base.
python3 tools/check-private-identifiers.py

# T647 slice6-m6/m7: test naming baseline + skip inventory gate
# (prints every skip that does not run in these legs).
python3 tools/check-test-hygiene.py

if [[ "$suite" == all || "$suite" == flutter || "$suite" == helper ]]; then
  # Desktop helper (T647): the helper is Windows-only code (named
  # pipes, service control) and does not compile on Linux at all,
  # so this Linux leg type-checks it -- tests included via
  # --all-targets -- for both shipped Windows targets. Actually
  # running its unit tests happens in the helper-windows CI job.
  if rustup target list --installed 2>/dev/null | grep -qx 'x86_64-pc-windows-msvc'; then
    cargo check --locked --all-targets --manifest-path services/helper/Cargo.toml \
      --features windows-service --target x86_64-pc-windows-msvc
    cargo check --locked --all-targets --manifest-path services/helper/Cargo.toml \
      --features windows-service --target aarch64-pc-windows-msvc
  elif [[ "$suite" != all ]]; then
    echo "windows-msvc rust targets not installed; run:" >&2
    echo "  rustup target add x86_64-pc-windows-msvc aarch64-pc-windows-msvc" >&2
    exit 1
  else
    echo "::warning::windows-msvc rust targets missing; helper Windows code not type-checked"
  fi
fi

if [[ "$suite" == all || "$suite" == flutter ]]; then
  flutter pub get --enforce-lockfile
  cargo test --locked --manifest-path plugins/code_forge/rust/Cargo.toml
  # Editor Flutter tests load this exact release library (see test support.dart).
  cargo build --locked --release --manifest-path plugins/code_forge/rust/Cargo.toml
  flutter analyze --no-pub
  # Report-only benches (tag 'bench', dart_test.yaml) stay out of
  # the required suite (T647 batch 7); run them manually with
  # flutter test --tags bench.
  flutter test --no-pub --concurrency=1 --reporter expanded --exclude-tags bench
  python3 -m unittest discover -s tools -p 'test_*.py' -v
  # Kotlin compile leg (T647), inside this required check for the
  # same branch-protection reason as the vendored suite. Needs
  # Java 17 and an Android SDK (CI sets both up).
  bash tools/check-kotlin.sh
fi

if [[ "$suite" == kotlin ]]; then
  bash tools/check-kotlin.sh
fi

if [[ "$suite" == all || "$suite" == core ]]; then
  (
    cd core
    # Do not silently rewrite dependency locks during a regression check.
    export GOFLAGS="${GOFLAGS:+$GOFLAGS }-mod=readonly"
    export CGO_ENABLED=1
    go test ./... -count=1 -timeout=10m
    go test -race ./... -count=1 -timeout=10m
    go vet ./...
    go test -tags=with_gvisor ./... -count=1 -timeout=10m
  )
fi

if [[ "$suite" == all || "$suite" == core || "$suite" == vendored ]]; then
  # Vendored Clash.Meta suite (T647): every package of the forked
  # kernel except the explicit, reasoned exclusions. Runs inside
  # the existing required "Go core regressions" check so branch
  # protection covers it without a new check name.
  python3 tools/run-vendored-tests.py
  # Vendored Docker integration module (core/Clash.Meta/test):
  # its tests need containers and host networking, so they never
  # run in PR CI -- but the module must still compile and vet
  # clean against the vendored kernel, or it rots silently until
  # someone runs it by hand. Compile only, never execute: no
  # Docker daemon is touched. GOPROXY=off matches the vendored
  # gate's offline contract (CI downloads modules explicitly).
  (
    cd core/Clash.Meta/test
    export GOFLAGS="${GOFLAGS:+$GOFLAGS }-mod=readonly"
    export GOPROXY=off
    export CGO_ENABLED=1
    go vet ./...
    compile_out="$(mktemp -d)"
    trap 'rm -rf "$compile_out"' EXIT
    go test -c -o "$compile_out/mihomo-test.test" .
  )
fi
