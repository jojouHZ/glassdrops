# Slice 01 — Monorepo Scaffold & Toolchain

**Status:** proposed, pending owner approval
**Roadmap:** `docs/plans/roadmap-mvp.md` — scope S1

## Goal

A buildable monorepo skeleton: `go build ./...` compiles a `cmd/server`
binary exposing `/healthz`, `pnpm build` produces an empty-but-valid TMA
bundle, and `GATE_SKIP_E2E=1 bash scripts/gate.sh` is green locally.
No product logic — only structure, contracts placeholders and the test
harness every later slice plugs into.

## Evidence base

- `runtime-and-server-topology.md` §1: single SPA bundle, no Module
  Federation; monorepo `packages/core` + `apps/tma`.
- `concept-tma-drop.md` §3.2: reuse Go monolith shape (`cmd/server`,
  `internal/`) and private layer patterns from openglass.
- Reference layout (read-only): openglass `internal/{api,config,relay,ws}`,
  `packages/core/{api,private,stores}`, `apps/pwa` — patterns only.
- Local toolchain present: node v24.11.1, pnpm 11.22.0,
  golangci-lint (`~/go/bin`), Go via `~/sdk/go` (gate.sh auto-picks).

## Scope

In: module/workspace init, server skeleton with `/healthz`, internal
package placeholders with doc comments, core/tma package skeletons with
smoke tests, lint configs, gate validation, CI workflow, README dev-setup.

Explicitly out: any room/relay/crypto logic (S2–S4), Telegram SDK wiring
beyond a mounted empty app (S5), bot code (S6), deploy (S8), E2E harness
(added when S5 lands; gate runs with `GATE_SKIP_E2E=1` until then).

## Ordered tasks (role · area · done-when)

1. **backend_agent** — Go root:
   - `go.mod` module `github.com/jojouHZ/glassdrops`, go 1.26
   - `cmd/server/main.go`: env config (`GLASSDROPS_LISTEN`, default
     `:8081`), `/healthz` JSON endpoint, graceful shutdown
   - `internal/config` minimal loader + unit test;
     placeholder packages with package-doc only: `internal/rooms`,
     `internal/relay`, `internal/ws`, `internal/tgauth`, `internal/edgeauth`
   - `.golangci.yml` adapted from openglass; `go test ./...` green
   - **commit boundary:** "server skeleton"
2. **frontend_core_agent** — workspace root:
   - `pnpm-workspace.yaml`, root `package.json` scripts: `typecheck`,
     `build`, `test`, `gate`, `verify:mvp-bundle` (bundle-size guard,
     single-bundle check per runtime doc)
   - `packages/core`: tsconfig strict, `vite` lib build, `vitest` smoke
     test; exports placeholder module graph mirroring `api/private/stores`
   - **commit boundary:** "workspace + core skeleton"
3. **tma_shell_agent** — `apps/tma`:
   - vite+vue3+pinia minimal app: mounts, renders placeholder screen,
     builds to single-bundle SPA; `telegram-web-app.js` **not** wired yet
   - vitest smoke test; typecheck passes
   - **commit boundary:** "tma shell skeleton"
4. **devops_agent** — CI:
   - `.github/workflows/ci.yml`: lint+test+build matrix matching gate
     (no PG service — zero-persistence); note: pushes touching workflows
     go through the HTTPS-token path (documented in SETUP_LOG §6)
   - Dockerfile multi-stage for server (scratch/distroless runtime)
   - **commit boundary:** "ci + dockerfile"
5. **testing_agent** — verification:
   - run full gate with `GATE_SKIP_E2E=1`; record results in slice report
   - coverage baseline documented (targets from testing_agent skill)
6. **documentation_agent** — README dev-setup section (EN): prerequisites,
   gate usage, repo layout map.

## Acceptance criteria

- `go build ./...`, `go test ./...`, `gofmt -l` empty, `golangci-lint run` clean
- `pnpm typecheck`, `pnpm build`, core+tma smoke tests green
- `pnpm verify:mvp-bundle` passes (single-bundle invariant documented)
- `GATE_SKIP_E2E=1 bash scripts/gate.sh` exits 0
- codegraph re-indexed after final commit (non-zero Go+TS nodes)

## Security/privacy boundaries

- No secrets, tokens or keys in repo; `.env.example` placeholders only
- Server binds loopback-configurable addr; no Telegram token usage yet
- AGPLv3 header in every new source file

## Open owner decisions (need answers before start)

1. Go module path `github.com/jojouHZ/glassdrops` — confirm.
2. Monolith-first (one binary = control plane + free edge) — confirm.
3. Vue TMA stack baseline: vue3 + vite + pinia + `@twa-dev/sdk` (wired in
   S5) — confirm, or prefer raw `telegram-web-app.js`.
4. CI workflow pushes will use the HTTPS-token path (workflow-scope token)
   — acknowledged?
5. `.golangci.yml` copy-adapted from openglass — ok?
