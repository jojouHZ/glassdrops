# GlassDrops

Instant end-to-end-encrypted transfer of files, passwords and secrets inside
Telegram — a Mini App (TMA) + Bot spin-off of
[OpenGlass](https://github.com/jojouHZ/openglass).

- **Zero-Persistence / RAM-Only** — no database, no registration, no history.
- **Hybrid transport** — WebRTC DataChannel P2P first, encrypted RAM-relay
  fallback (TTL ~15 min, view-once burn, zero-trace teardown).
- **Powered by OpenGlass E2EE Engine** — reuse of the OpenGlass Go monolith
  (WebSocket hub, ephemeral rooms, resync) and private crypto layer.

Status: pre-development. Founding concept documents (RU, local-only) live in
the repo root; English docs land in `docs/` as implementation begins.

## Development infrastructure

- `.devin/` — agent system config and skills (local-only)
- `.codegraph/` — code-graph index + MCP server (local-only)
- `scripts/vectorize_docs.py` — docs → BGE-large → Qdrant `glassdrops_docs`
- `scripts/tei_shim.py` — local `/embed` endpoint (BGE-large on CPU)
- `scripts/gate.sh` — local gate (`pnpm gate`)

## License

AGPL-3.0-only
