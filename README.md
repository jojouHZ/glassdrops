# GlassDrops

**Instant end-to-end-encrypted transfer of files, passwords and secrets —
inside Telegram.** A Mini App + Bot spin-off of
[OpenGlass](https://github.com/jojouHZ/openglass).

> Status: **pre-MVP** (open development). Bot: `@glassdrops_bot` —
> not live yet.

## What it does

- **Drop anything** — files, passwords, secrets — into any Telegram chat
  in a couple of taps, no registration, no installs, no cloud copies.
- **End-to-end encrypted** — AES-GCM over ECDH with SAS verification;
  relay keys live only in the `#fragment` of the drop link and never
  reach the server.
- **Zero-Persistence / RAM-only** — no database, no history, no logs with
  IPs. Payloads sit in memory with hard TTLs (~15 min) and are zeroed on
  burn — `view-once` by design.
- **Hybrid transport** — direct WebRTC DataChannel P2P when both sides
  are online (any file size, zero server load), encrypted RAM-relay
  fallback otherwise.
- **No compression, no limits theater** — heavy media goes uncompressed;
  free tier covers async relay up to 50 MB / 15 min.

## Why it exists

Telegram secret chats don't exist on desktop, and cloud drives demand
accounts and leave traces. GlassDrops is the missing "send it once, burn
it after" primitive inside every Telegram client. It is also the public
showcase of the OpenGlass E2EE engine — every drop carries the
**Powered by OpenGlass E2EE** badge.

## Architecture (MVP)

```
[Sender TMA] ── WS signaling (SDP/SAS) ──► [Go server — RAM only]
     │                                            │
     ├──── WebRTC DataChannel (P2P, preferred) ───┤
     └──── encrypted RAM relay (fallback) ────────┘
                                                   │
[Receiver TMA] ◄── download + decrypt ─────────────┘
```

Monolith-first: one Go binary acts as control plane and free edge node;
the control-plane/edge contracts (edge JWT, room registry, WS envelope)
follow `docs/architecture/runtime-topology.md` so multi-tier pools are a
deployment change later, not a rewrite.

- `packages/core` — platform-agnostic engine: Web Crypto E2EE, WebRTC
  transport, chunking, session state machine (TypeScript, Vue 3 + Vite)
- `apps/tma` — Telegram Mini App shell (single optimized SPA bundle)
- `cmd/server` + `internal/` — Go backend: WS hub, ephemeral rooms,
  TTL janitor, anti-abuse

## Documentation

- [Concept](docs/concept.md) — product concept and user stories
- [Runtime & server topology](docs/architecture/runtime-topology.md) —
  contracts, JWT claims, WS protocol
- [Monetization & infra](docs/monetization.md) — tiers, unit economics,
  phased launch (fake door)
- [Anti-abuse & observability](docs/anti-abuse.md) — rate limits,
  quarantine, owner digest
- [Roadmap](docs/plans/roadmap-mvp.md) — MVP scope breakdown (S0–S8)

## Contributing / Security / License

See [CONTRIBUTING.md](CONTRIBUTING.md) and [SECURITY.md](SECURITY.md).

## License

Licensed under the [Prosperity Public License 3.0.0](LICENSE) —
**source-available, free for noncommercial use**:

- **Free forever** for personal projects, research, education, hobby,
  charitable/educational/government organizations.
- **Commercial use**: a thirty-day trial is included; companies must
  purchase a commercial license once it expires — contact
  jojou112@gmail.com.
- This is deliberately not OSI-"open-source": the license exists so the
  project cannot be commercially outrun by a better-funded copy, while
  staying fully readable, auditable and hackable for everyone else.

Powered by, and a showcase for, the OpenGlass project.

## Development

### Prerequisites

- **Go 1.27+** (toolchain auto-detected by the gate from `~/sdk/go` or `/usr/local/go`)
- **Node.js 24+** and **pnpm 11** (`corepack enable` or `npm i -g pnpm`)
- **golangci-lint** v2 on PATH (for the gate's lint step)
- Docker (optional, for the image build)

### Quick start

```bash
pnpm install                     # install workspace deps
GATE_SKIP_E2E=1 bash scripts/gate.sh   # full local verification gate
go run ./cmd/server              # start the server on :8081
curl localhost:8081/healthz      # {"status":"ok",...}
```

### Gate

`scripts/gate.sh` runs everything CI runs, locally, in one command:

```bash
pnpm gate                        # full gate (requires E2E harness — not yet present)
GATE_SKIP_E2E=1 pnpm gate        # skip browser E2E (current default until S5)
GATE_ONLY=go pnpm gate           # Go side only
GATE_ONLY=web pnpm gate          # web side only
```

### Repository layout

| Path | Contents |
|------|----------|
| `cmd/server` | Server entrypoint (monolith: control plane + edge contracts) |
| `internal/config` | Env configuration loader |
| `internal/rooms` | Ephemeral room manager (S3) |
| `internal/relay` | Encrypted RAM relay (S3) |
| `internal/ws` | WebSocket hub + signaling (S3) |
| `internal/tgauth` | Telegram initData HMAC validation (S4) |
| `internal/edgeauth` | Edge JWT validation (S4) |
| `packages/core` | Crypto engine, WebRTC transport, session state — platform-agnostic |
| `apps/tma` | Telegram Mini App shell (thin layer over core) |
| `docs/architecture` | Runtime topology and distributed contracts |
| `docs/plans` | Roadmap and slice plans |
| `scripts` | Gate, vectorization, dev tooling |

The architecture contract lives in
[`docs/architecture/runtime-topology.md`](docs/architecture/runtime-topology.md).
