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
Licensed under [AGPL-3.0-only](LICENSE) — powered by, and a showcase for,
the OpenGlass project.
