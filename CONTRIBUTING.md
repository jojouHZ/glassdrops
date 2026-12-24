# Contributing to GlassDrops

Thanks for your interest. GlassDrops is currently in a pre-MVP phase driven
by a single maintainer; external contributions are welcome through GitHub.

## How to contribute

- Bug reports and enhancement requests: open a
  [GitHub issue](https://github.com/jojouHZ/glassdrops/issues).
- Code changes: open a pull request against `main`. Keep changes focused;
  describe the problem and the approach in the PR body.
- Security issues: do NOT file a public issue — use GitHub private
  vulnerability reporting as described in [SECURITY.md](SECURITY.md).

## Requirements for acceptable contributions

- **Language:** all committed documentation and code comments are in English.
- **License:** contributions are licensed under AGPLv3; new source files
  carry the SPDX header
  (`Copyright (C) 2026 GlassDrops contributors` /
  `SPDX-License-Identifier: AGPL-3.0-only`).
- **Tests:** new features and bug fixes come with tests. `go test ./...`
  and `pnpm test` in `apps/tma` and `packages/core` must pass.
- **CI green:** gofmt, golangci-lint, vue-tsc typecheck, and the test
  suites are enforced in CI.
- **Zero-Persistence invariant:** no database, no disk writes of user
  payloads, no persistent user records. `initData` is validated in RAM and
  never logged. Chunk bytes are zeroed on burn/TTL. Contributions that
  weaken this invariant are rejected by design.
- **Zero-knowledge boundary:** decryption keys live only in the `#fragment`
  of drop links or inside ECDH sessions — they must never reach the server.
- **Docs stay true:** if your change alters API behavior, error codes, WS
  events, routes, or feature status, update the matching doc in the same
  commit or PR.

## Commit style

Small, ordered commits — one logical step each. Describe *why*, not only
*what*.
