# GlassDrops MVP Roadmap — Scope Breakdown

**Status:** proposed, pending owner approval
**Sources:** `concept-tma-drop.md` (§6 launch plan), `runtime-and-server-topology.md`
(contracts), `monetization-and-infra.md` (phases), `anti-abuse-and-dashboard.md`

## Guiding decisions

1. **Monolith-first topology.** The target architecture (Control Plane +
   multi-tier Edge pools) is the *contract shape*, not the MVP deployment.
   MVP runs one Go binary acting as control plane + free edge node on one
   VPS (~€6, per unit economics doc). API contracts (`POST /rooms`,
   `/resolve`, edge JWT claims, WS envelope) are implemented as specified,
   so the split into pools later is a deployment change, not a rewrite.
2. **Free tier only for MVP.** Pass24/Pro/Stars/S3/R2 are post-MVP
   (Fake Door votes decide). `402` responses carry `status: coming_soon`.
3. **No Module Federation** — single optimized SPA bundle
   (`apps/tma` + `packages/core`), per runtime doc §1.
4. **Reuse, don't fork:** port WS hub / ephemeral rooms / resync and the
   private crypto layer patterns from `openglass` file-by-file as slices
   demand — never bulk-copy, never modify the openglass tree.

## Scope map (MVP)

| # | Scope | Contents | Depends on |
|---|-------|----------|------------|
| S0 | **Open-source docs & knowledge base** | LICENSE (Prosperity 3.0.0 — changed from AGPLv3 post-S0), proper README, CONTRIBUTING, SECURITY, CHANGELOG, EN translations of the 4 concept docs into `docs/`, vectorization refresh | — |
| S1 | **Repo scaffold & toolchain** | Go module, `cmd/server` healthz, `internal/` placeholders, pnpm workspace (`packages/core`, `apps/tma`), green `gate`, CI | — |
| S2 | **Core crypto engine** (`packages/core`) | ECDH key exchange, AES-GCM chunk encrypt/decrypt, SAS derivation (emoji), session state machine, chunker — pure TS + vitest | S1 |
| S3 | **Backend core: rooms + signaling + RAM relay** | WS hub (ported pattern), ephemeral rooms in `sync.Map`, TTL janitor, **parser hardening per risks R3: size validation before allocation, recover() per WS goroutine, fuzz targets for chunk-frame + envelope parsers** (5s tick, zeroing), binary chunk frames (12-byte header contract), resync, OOM watermark (70% → P2P-only) | S1 |
| S4 | **TMA auth + control API** | `initData` HMAC-SHA256 validation, `POST /api/v1/rooms`, `GET /rooms/{id}/resolve`, edge JWT (EdDSA), base rate limiting (429) | S3, **initData as R4 anti-clone layer (mandatory on every control request), deploy-time EdDSA keypair + salt generation design per R2** |
| S5 | **TMA shell UI + transport** | Drop zone UI, WS client, WebRTC DataChannel P2P with 2.5s relay fallback, progress/cancel, `WebApp.downloadFile`, tg-theme tokens, closing confirmation, burn UX | S2, S3 |
| S6 | **Bot surface** | `/start`, inline mode result cards, `switchInlineQuery`, deeplink `startapp=r_<room>#<key>` routing | S4 |
| S7 | **Anti-abuse + owner observability** | **Env-configured (never hardcoded, per R1)** tiered rate limits, upload timeout (60s), fresh-account throttling, `POST /rooms/{id}/report` + auto-burn quarantine, abuse_score strikes, admin digest + 4 push alerts in bot chat | S4, S6 |
| S8 | **Fake door + release** | "Coming soon" buttons + `POST /waitlist/vote` (bbolt, hashed ids), Tip Jar placeholder, VPS deploy, domain+SSL (Caddy), seeding | S5–S7, **deploy-time key generation + rotation runbook per R2** |

**Post-MVP (explicitly out):** Telegram Stars payments, Pass 24h, Pro tiers,
Cloudflare R2 / S3 presigned uploads, multi-tier edge pools, coturn,
multi-file/folder drops, permanent desks with PIN, K-factor analytics
beyond the digest.

## Quality bars applied to every slice

- regression-first where applicable; layer tests before each commit;
  full `pnpm gate` at slice boundary; owner review before `status:next`
- AGPLv3 headers in new files; English comments/docs
- zero-persistence invariant: no disk writes of user data, `initData`
  never logged, chunk bytes zeroed on burn/TTL
