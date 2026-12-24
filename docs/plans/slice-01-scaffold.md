# Slice 01 — Monorepo Scaffold & Toolchain (detailed)

**Status:** proposed, pending owner approval
**Roadmap:** `docs/plans/roadmap-mvp.md` — scope S1
**Execution model:** role-owned ordered tasks with commit boundaries;
push only on owner command. No product logic in this slice.

## 1. Goal and expected behavior

A buildable monorepo skeleton in which:

- `go build ./...` compiles a `cmd/server` binary that serves `GET /healthz`
  returning `{"status":"ok","service":"glassdrops","version":"dev"}` with
  HTTP 200, and shuts down gracefully on SIGINT/SIGTERM (in-flight
  connections drained, exit code 0).
- `pnpm install && pnpm build` produces an empty-but-valid single-bundle
  TMA SPA in `apps/tma/dist/` plus a core library build in
  `packages/core/dist/`.
- `GATE_SKIP_E2E=1 bash scripts/gate.sh` exits 0 — every step green.
- `curl localhost:8081/healthz` answers while the server binary runs.
- codegraph re-indexed after the final commit shows non-zero Go and TS
  nodes.

## 2. Evidence base

- `docs/architecture/runtime-topology.md` §1: single optimized SPA bundle,
  no Module Federation; monorepo `packages/core` + `apps/tma`;
  monolith-first (one binary = control plane + edge contracts).
- `docs/concept.md` §3.2: reuse Go monolith shape (`cmd/server`,
  `internal/`) from openglass.
- `AGENTS.md` invariant #8: zero-persistence — **no Postgres/Redis/SQLite
  anywhere**, including test infra.
- Reference layout (read-only, never modified): openglass
  `internal/{api,config,relay,ws}`, `packages/core/tsconfig.json`,
  root `package.json` scripts, `scripts/gate.sh` (already adapted in
  glassdrops), `.golangci.yml` minimal profile.
- Local toolchain verified present: node v24.11.1, pnpm 11.22.0,
  Go 1.26 via `~/sdk/go` (gate auto-picks), golangci-lint in `~/go/bin`.
- Knowledge preflight status: codegraph 0 nodes (no code yet — expected);
  `glassdrops_docs` 262 points, vectorized after S0 commit `ac4595e` —
  fresh relative to all docs this plan depends on.

## 3. Scope

**In:** Go module + server skeleton with `/healthz`; internal package
placeholders (package-doc only); pnpm workspace; `packages/core` skeleton
with smoke tests; `apps/tma` skeleton with smoke tests; lint configs;
bundle guard; CI workflow; Dockerfile; README dev-setup section.

**Explicitly out (with target slice):**

- Any crypto (ECDH/AES-GCM/SAS/chunker) → S2
- Room manager, WS hub, relay, TTL janitor → S3
- `initData` HMAC validation, control API endpoints → S4
- `telegram-web-app.js` / `@twa-dev/sdk` wiring, theme integration,
  real screens → S5
- Bot code, inline mode → S6
- Rate limiting, admin digest → S7
- E2E harness (Playwright/Telegram client matrix) → lands with S5;
  gate runs with `GATE_SKIP_E2E=1` until then
- Deployment, real VPS, domain/TLS → S8

## 4. Target file tree (end of slice)

```
glassdrops/
├── go.mod                          # module github.com/jojouHZ/glassdrops, go 1.26
├── .golangci.yml                   # v2 minimal profile (see task 1.4)
├── .env.example                    # GLASSDROPS_LISTEN placeholder, commented
├── Dockerfile                      # multi-stage server build (task 4.2)
├── package.json                    # workspace root scripts (task 2.1)
├── pnpm-workspace.yaml             # packages/*, apps/* + build deps + overrides
├── cmd/
│   └── server/
│       └── main.go                 # config load, mux, /healthz, graceful shutdown
├── internal/
│   ├── config/
│   │   ├── config.go               # env loader: ListenAddr
│   │   └── config_test.go          # unit test: defaults + override
│   ├── rooms/room.go               # package-doc placeholder only
│   ├── relay/relay.go              # package-doc placeholder only
│   ├── ws/ws.go                    # package-doc placeholder only
│   ├── tgauth/tgauth.go            # package-doc placeholder only
│   └── edgeauth/edgeauth.go        # package-doc placeholder only
├── packages/
│   └── core/
│       ├── package.json            # @glassdrops/core, vitest config inline
│       ├── tsconfig.json           # strict, ES2022, bundler resolution
│       ├── vite.config.ts          # lib build (ESM)
│       └── src/
│           ├── index.ts            # re-exports module graph
│           ├── api/index.ts        # placeholder: control API client types
│           ├── private/index.ts    # placeholder: crypto engine surface
│           ├── transport/index.ts  # placeholder: webrtc/relay transport surface
│           ├── stores/index.ts     # placeholder: session state surface
│           └── smoke.test.ts       # vitest: module graph imports resolve
├── apps/
│   └── tma/
│       ├── package.json            # @glassdrops/tma + verify:mvp-bundle script
│       ├── tsconfig.json
│       ├── vite.config.ts          # vue3, single-file-ish bundle settings
│       ├── vitest.config.ts
│       ├── index.html              # CSP meta placeholder, #app mount
│       ├── scripts/
│       │   └── verify-mvp-bundle.mjs  # bundle guard (task 3.4)
│       └── src/
│           ├── main.ts             # createApp + pinia, mount
│           ├── App.vue             # placeholder screen: name + version
│           └── smoke.test.ts       # vitest: App mounts (jsdom/happy-dom)
└── .github/
    └── workflows/
        └── ci.yml                  # lint+test+build matrix (task 4.1)
```

Every new source file carries the AGPLv3 header:
`Copyright (C) 2026 GlassDrops contributors` / `SPDX-License-Identifier: AGPL-3.0-only`.

## 5. Ordered tasks (role · detail · done-when)

### Task 1 — backend_agent: Go root + server skeleton
1.1 `go mod init github.com/jojouHZ/glassdrops`; `go 1.26` directive.
    **Zero external dependencies in this slice** — stdlib `net/http` only.
    gorilla/websocket and golang-jwt land in S3/S4 when actually needed.
1.2 `internal/config/config.go`: `Load()` reading `GLASSDROPS_LISTEN`
    (default `:8081`); struct `Config{ListenAddr string}`; fail fast on
    malformed value (must parse as host:port). `config_test.go` covers:
    default when env unset, override when set, error on garbage. Use
    `t.Setenv` — no global state.
1.3 `cmd/server/main.go`: `http.ServeMux` with `GET /healthz` handler
    writing JSON `{"status":"ok","service":"glassdrops","version":"dev"}`
    (`version` injected via `-ldflags -X` later; const `dev` for now).
    `http.Server` with read/write/header timeouts (10s/10s/5s), graceful
    shutdown: signal.NotifyContext on SIGINT/SIGTERM → `srv.Shutdown` with
    5s timeout → exit 0. No logging of any request bodies ever (comment in
    code referencing zero-persistence invariant).
1.4 `.golangci.yml` v2 minimal profile adapted from openglass: enable
    `errcheck, govet, staticcheck, ineffassign, gosec`; formatter `gofmt`;
    **no exclusions yet** (openglass excludes its local tooling — we have
    none in the Go tree).
1.5 Placeholder packages `internal/{rooms,relay,ws,tgauth,edgeauth}`: one
    file each containing ONLY the AGPL header + a `// Package X ...` doc
    comment describing the future contract per `runtime-topology.md`
    (e.g. edgeauth: "Edge JWT validation, EdDSA, per runtime-topology §4.2")
    + `package x`. No types, no interfaces — contracts emerge with the
    implementing slices. (Interfaces designed up-front rot; package-doc
    anchors intent.)
1.6 Verify: `go build ./...`, `go vet ./...`, `go test ./...` green,
    `gofmt -l` empty, `golangci-lint run` clean. Manual smoke:
    run binary, `curl /healthz` → 200 JSON, Ctrl-C → clean exit.
**Commit boundary:** `Add Go server skeleton with /healthz` (files:
go.mod, .golangci.yml, .env.example, cmd/, internal/)

### Task 2 — frontend_core_agent: workspace root + core skeleton
2.1 Root `package.json`: name `glassdrops`, `private: true`,
    `packageManager: pnpm@11.22.0`, scripts:
    `build` = `pnpm -r build`, `test` = `pnpm -r test`,
    `typecheck` = `pnpm -r typecheck`,
    `verify:mvp-bundle` = `pnpm --filter @glassdrops/tma verify:mvp-bundle`,
    `gate` = `bash scripts/gate.sh`. **No `dev` script yet** (nothing to
    serve usefully in S1; lands in S5 with the real shell).
2.2 `pnpm-workspace.yaml`: `packages/*`, `apps/*`; `onlyBuiltDependencies:
    [esbuild]`; overrides copied from openglass **only for chains that
    actually appear** after install (`glob`, `minimatch`, `ws` if the
    vitest chain pulls vulnerable ranges — verify with `pnpm audit` during
    the task, add as needed, do not blind-copy).
2.3 `packages/core/tsconfig.json`: exactly the openglass profile —
    ES2022/ESNext/bundler, `strict`, `verbatimModuleSyntax`, `noEmit`.
2.4 `packages/core/package.json`: `@glassdrops/core`, type `module`,
    scripts `build` (vite lib build), `test` (vitest run), `typecheck`
    (tsc --noEmit). Deps: `vitest`, `typescript`, `vite` as devDeps.
    **No runtime deps in this slice** — crypto/transport land in S2/S3
    with their implementations.
2.5 `src/` module graph placeholders: `api/`, `private/`, `transport/`,
    `stores/` each exporting a single documented type alias or const
    (e.g. `export type RoomTier = 'free' | 'pass24' | 'pro'` in `api` —
    terminology anchor from the contracts doc). `index.ts` re-exports all.
    `smoke.test.ts`: imports the graph, asserts the tier union exists.
2.6 Verify: `pnpm install` clean, `pnpm --filter @glassdrops/core test`
    green, typecheck green, lib build produces `dist/`.
**Commit boundary:** `Add pnpm workspace and core package skeleton`

### Task 3 — tma_shell_agent: apps/tma skeleton
3.1 `apps/tma`: vite + vue3 + pinia minimal. `App.vue` renders a centered
    placeholder: product name, version, "Drop zone — coming in S5" text.
    Plain CSS, dark-neutral background; **no theme variables yet** (that's
    S5 with `--tg-theme-*`), but no hardcoded light-only colors either.
3.2 `src/main.ts`: `createApp(App).use(createPinia()).mount('#app')`.
3.3 `smoke.test.ts` (vitest + @vue/test-utils, jsdom or happy-dom):
    mounts App, asserts the placeholder text renders.
3.4 `scripts/verify-mvp-bundle.mjs` — the single-bundle guard:
    after build, scan `dist/assets/`; FAIL if any file matching
    `remoteEntry` or `__federation` exists (Module Federation must never
    return); FAIL if more than 1 JS entry chunk exists beyond allowed
    async chunks — for S1: exactly 1 entry JS + at most small lazy chunks;
    WARN if total JS+CSS gzip estimate exceeds 500 KB (soft budget anchor
    for the <300ms cold start goal; hard enforcement tuned in S5).
    Documented in the script header why the invariant exists
    (runtime-topology §1).
3.5 `index.html`: `<meta charset>`, viewport with `viewport-fit=cover`,
    placeholder CSP meta tag commented out with a TODO referencing the
    security requirements (real CSP lands when the shell talks to the
    backend — deciding it now without the API surface is guessing).
3.6 **Explicitly NOT done:** `telegram-web-app.js` script tag, SDK install,
    `WebApp.ready()` — S5. The app must build and mount in a plain browser
    tab today.
3.7 Verify: `pnpm --filter @glassdrops/tma build` green, smoke test x3
    green (anti-flake repeat already in gate), `verify:mvp-bundle` passes.
**Commit boundary:** `Add TMA shell skeleton`

### Task 4 — devops_agent: CI + Dockerfile
4.1 `.github/workflows/ci.yml`: jobs mirroring the gate — `go` (setup-go
    1.26, gofmt check, golangci-lint-action, `go test -race ./...`) and
    `web` (setup-node 24, pnpm cache, install --frozen-lockfile, typecheck,
    unit tests, build, bundle guard). **No Postgres service** — zero-persistence.
    Triggers: push to main + PRs. Pin actions by SHA or latest stable major
    per repo convention (check what openglass CI does — follow it).
    NOTE: pushes touching `.github/workflows/**` require the HTTPS-token
    path (deploy keys are forbidden from workflow changes) — already
    documented in `docs/SETUP_LOG.md` §6.
4.2 `Dockerfile` (server only): multi-stage — `golang:1.26` builder,
    `CGO_ENABLED=0 go build -ldflags '-s -w'`, runtime `scratch` or
    `gcr.io/distroless/static-debian12` (decide during implementation:
    distroless if CA certs needed for outbound TLS in later slices —
    they will be, for Telegram API — so distroless). EXPOSE 8081.
    `.dockerignore`: node_modules, dist, .codegraph, .venv-kb, docs.
4.3 Verify: `docker build` succeeds locally if Docker is available
    (mark honestly if the local daemon is unavailable — CI is then the
    verification surface).
**Commit boundary:** `Add CI workflow and server Dockerfile`
(push via HTTPS-token path because of the workflow file)

### Task 5 — testing_agent: verification pass
5.1 Run full `GATE_SKIP_E2E=1 bash scripts/gate.sh` from a clean shell;
    record the summary output verbatim in the slice report.
5.2 Coverage baseline: measure `go test -cover ./...` and vitest
    coverage; document actual numbers in the report as the baseline —
    targets (>80% Go / >75% core) apply from S2 onward when real logic
    exists; in S1 coverage is trivially high on near-empty code and is
    reported for honesty, not as a quality signal.
5.3 Negative checks: confirm the gate FAILS when it should — temporary
    deliberate break (e.g. gofmt violation) in a scratch copy or stash,
    verify FAIL output, restore. One such probe minimum, documented.

### Task 6 — documentation_agent: README dev-setup
6.1 Add `## Development` section to README.md (EN): prerequisites
    (Go 1.26, node 24, pnpm 11), `pnpm install`, gate usage incl.
    `GATE_ONLY`/`GATE_SKIP_E2E`, repo layout map (one line per top-level
    dir), link to `docs/architecture/runtime-topology.md`.
**Commit boundary:** `Document dev setup in README` (may fold into task 4
boundary if trivial — owner discretion at execution time)

### Task 7 — knowledge_agent: post-slice refresh
7.1 `.codegraph/codegraph index -root .` after the final commit — verify
    non-zero Go/TS/Vue nodes; report counts.
7.2 Re-vectorize `docs/` if the plan or README changed during execution.
7.3 Journal entry per AGENTS.md build-journal rule: deferred — S1 is
    scaffolding, journal entries start when design decisions exist (S2+);
    note this decision in the slice report.

### Audit/advisory (no file changes this slice)
- **security_agent:** audit — verify no secrets/tokens in tree, `.env.example`
  placeholders only, `index.html` has no unsafe-inline CSP hole, Dockerfile
  runs as non-root (distroless default) — findings into the slice report.
- **product_manager / design_agent:** no involvement in S1 (no user-facing
  surface) — explicitly noted so nobody claims their review.
- **code_review_agent:** review pass over each commit boundary diff before
  the owner review — style/best-practice notes only.
- **task_agent:** optionally create GitHub Issues mirroring the 7 tasks if
  the owner wants board tracking — question 6 below.

## 6. Acceptance matrix

| # | Check | Command / method | Pass condition |
|---|-------|------------------|----------------|
| A1 | Go build | `go build ./...` | exit 0 |
| A2 | Go tests | `go test -race -count=1 ./...` | all pass |
| A3 | Go format | `gofmt -l cmd internal` | empty output |
| A4 | Go lint | `golangci-lint run ./...` | clean |
| A5 | Health endpoint | run binary + `curl -s localhost:8081/healthz` | HTTP 200, JSON body has `"status":"ok"` |
| A6 | Graceful shutdown | SIGTERM to running binary | exit 0 within 5s, no error log |
| A7 | Workspace install | `pnpm install` | exit 0, lockfile committed |
| A8 | Typecheck | `pnpm typecheck` | exit 0 |
| A9 | Unit tests | `pnpm test` (core + tma) | all pass, tma x3 stable |
| A10 | Build | `pnpm build` | core dist + tma dist produced |
| A11 | Bundle guard | `pnpm verify:mvp-bundle` | single-bundle invariant passes |
| A12 | Full gate | `GATE_SKIP_E2E=1 bash scripts/gate.sh` | exit 0, all steps ok |
| A13 | Negative probe | deliberate gofmt break | gate reports FAIL |
| A14 | Docker build | `docker build -t glassdrops:dev .` | succeeds (or honestly reported unavailable) |
| A15 | CI green | push to main via HTTPS-token path | both jobs green on first run |
| A16 | Codegraph | re-index after final commit | Go + TS nodes non-zero |
| A17 | No cyrillic in committed files | `grep -rP '[\x{0400}-\x{04FF}]'` over new files | clean |
| A18 | No secrets | manual + `gosec` | no tokens/keys anywhere |

## 7. Security/privacy boundaries (what must NOT happen)

- No Telegram bot token anywhere in the repo or `.env.example` — even
  commented real tokens are a hard fail.
- No dependency on Postgres/Redis/SQLite or any disk persistence — grep
  the lockfile and go.mod for `pgx`, `redis`, `sqlite` as a negative check.
- Server must not log request bodies or headers beyond method+path+status.
- `verify:mvp-bundle` must fail on any Module Federation artifact.
- Docker image runs as non-root (distroless nonroot tag or `USER` directive).
- No `telegram-web-app.js` inclusion — S1 must be Telegram-free so that a
  premature partial integration can't leak `initData` handling before the
  HMAC validation exists in S4.

## 8. Commit boundaries and push policy

4–5 small local commits at the boundaries marked above. No push during
execution; final push of the whole slice on owner command. The
workflow-touching commit requires the HTTPS-token path
(`git push https://x-access-token:$(gh auth token)@github.com/jojouHZ/glassdrops.git main`).

## 9. Dependencies between slices

- S2 (crypto engine) plugs into `packages/core/src/private/` — the
  placeholder module graph is its landing zone.
- S3 (backend core) fills `internal/{rooms,relay,ws}` — package docs
  already anchor the contracts.
- S4 fills `internal/{tgauth,edgeauth}` + `packages/core/src/api`.
- S5 fills `apps/tma` for real — everything in S1 is throwaway-proof
  (nothing in the skeleton constrains later UI decisions).

## 10. Open owner decisions (needed before start)

1. Go module path `github.com/jojouHZ/glassdrops` — confirm.
2. Monolith-first, zero external Go deps in S1 (stdlib only) — confirm.
3. Vue TMA baseline: vue3 + vite + pinia now, `@twa-dev/sdk` in S5 —
   confirm (alternative: raw `telegram-web-app.js`).
4. CI workflow push via the HTTPS-token path — acknowledged?
5. Docker runtime base: distroless nonroot (recommended, CA certs needed
   later for Telegram API) vs scratch — pick.
6. GitHub Issues/board tracking for slice tasks — yes (task_agent creates
   7 issues) or skip for now?
7. Bundle budget: 500 KB gzip soft-warn in S1 — acceptable anchor?
