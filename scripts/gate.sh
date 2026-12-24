#!/usr/bin/env bash
# Copyright (C) 2026 Suleimanov Roman Muzafeddinovich and contributors
# SPDX-License-Identifier: LicenseRef-Prosperity-3.0.0
#
# Local gate — everything CI runs, in one command, for branches that are not
# pushed (so CI cannot vouch for them). Fails fast; prints a summary.
#
#   pnpm gate                # full gate
#   GATE_ONLY=go pnpm gate   # Go side only (gofmt, lint, race tests)
#   GATE_ONLY=web pnpm gate  # web side only (typecheck, unit, build, guard, E2E)
#   GATE_SKIP_E2E=1 …        # skip the browser run (e.g. no WebView harness)
#
# Needs: Go + golangci-lint on PATH, and for E2E: the WebView/Telegram client
# harness once it exists. No Postgres — GlassDrops is Zero-Persistence by
# design (RAM-only relay), so there are no store-parity tests to gate.
#
# Local toolchain defaults: when Go or a Playwright browser cache exist in
# their usual per-user locations and the variables are not already set,
# they are picked up automatically. CI sets its own environment.
set -uo pipefail
cd "$(dirname "$0")/.."

# --- local toolchain defaults (only when present and not already set) ---
if ! command -v go >/dev/null 2>&1; then
  for d in "$HOME/sdk/go/bin" /usr/local/go/bin; do
    [ -x "$d/go" ] && PATH="$d:$PATH" && break
  done
fi
[ -d "$HOME/go/bin" ] && case ":$PATH:" in *":$HOME/go/bin:"*) ;; *) PATH="$HOME/go/bin:$PATH";; esac
export PATH
if [ -z "${PLAYWRIGHT_BROWSERS_PATH:-}" ] && [ -d "$HOME/pw-browsers" ]; then
  export PLAYWRIGHT_BROWSERS_PATH="$HOME/pw-browsers"
fi
if [ -z "${LD_LIBRARY_PATH:-}" ] && [ -d "$HOME/pwlibs/usr/lib/x86_64-linux-gnu" ]; then
  export LD_LIBRARY_PATH="$HOME/pwlibs/usr/lib/x86_64-linux-gnu"
fi

only="${GATE_ONLY:-all}"
case "$only" in all|go|web) ;; *) echo "GATE_ONLY must be all, go or web (got: $only)" >&2; exit 2;; esac
run_go() { [ "$only" = all ] || [ "$only" = go ]; }
run_web() { [ "$only" = all ] || [ "$only" = web ]; }

results=()
failed=0

step() {
  local name="$1"; shift
  printf '\n=== %s\n' "$name"
  if "$@"; then results+=("ok    $name"); else results+=("FAIL  $name"); failed=1; fi
}

repeat() { # repeat N cmd… — a flaky test must not pass by luck
  local n="$1"; shift
  for _ in $(seq "$n"); do "$@" || return 1; done
}

if run_go; then
  step "gofmt"            bash -c 'test -z "$(gofmt -l cmd internal)" || { gofmt -l cmd internal; exit 1; }'
  step "golangci-lint"    golangci-lint run ./...
  step "go test -race"    go test -race -count=1 ./...
fi
if run_web; then
  step "typecheck"        pnpm typecheck
  step "core tests"       pnpm --filter @glassdrops/core test
  step "tma tests x3"     repeat 3 pnpm --filter @glassdrops/tma test
  step "build"            pnpm build
  step "mvp bundle guard" pnpm verify:mvp-bundle
  if [ -z "${GATE_SKIP_E2E:-}" ]; then
    step "e2e (WebView harness)" pnpm --filter @glassdrops/tma e2e
  else
    results+=("skip  e2e (GATE_SKIP_E2E set)")
  fi
fi

# Policy checks (project invariants as code) always run.
step "zero-persistence guard" bash scripts/check-zero-persistence.sh
step "license headers"       bash scripts/check-license-headers.sh
step "no-cyrillic policy"    bash scripts/check-no-cyrillic.sh

printf '\n=== gate summary\n'
printf '%s\n' "${results[@]}"
exit "$failed"
