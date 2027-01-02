# Ristrel Drop

A Telegram Mini App and bot for live, end-to-end encrypted transfer of files
and text between two people, or between your own devices.

> Status: early development. No transfer functionality yet.

## Design

- **Live transfer.** Both sides are connected at the same time.
- **Nothing stored.** The server connects the two sides and relays encrypted
  traffic. It keeps no files or messages.
- **WebRTC over TURN**, so sessions work on mobile and corporate networks.
- **Verified sessions.** Both sides compare a short code before transferring.

See [the architecture overview](docs/architecture/overview.md).

## Development

Prerequisites: Go 1.27+, Node.js 24+, pnpm 11, golangci-lint v2. Docker is
optional.

```bash
pnpm install
GATE_SKIP_E2E=1 pnpm gate     # all local checks
go run ./cmd/server           # http://localhost:8081/healthz
```

`GATE_ONLY=go` or `GATE_ONLY=web` limits the gate to one side.

| Path | Contents |
|------|----------|
| `cmd/server`, `internal/` | Go server: authentication, signaling, TURN credentials |
| `packages/core` | Platform-independent transfer and crypto engine |
| `apps/tma` | Telegram Mini App |
| `scripts` | Gate and policy checks |

## Contributing, security, license

See [CONTRIBUTING.md](CONTRIBUTING.md) and [SECURITY.md](SECURITY.md).
Source-available under the [Prosperity Public License 3.0.0](LICENSE).
