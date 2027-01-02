# Contributing to Ristrel Drop

Thanks for your interest. Ristrel Drop is currently in a pre-MVP phase driven
by a single maintainer; external contributions are welcome through GitHub.

## How to contribute

- Bug reports and enhancement requests: open a
  [GitHub issue](https://github.com/jojouHZ/ristrel-drop/issues).
- Code changes: open a pull request against `main`. Keep changes focused;
  describe the problem and the approach in the PR body.
- Security issues: do NOT file a public issue — use GitHub private
  vulnerability reporting as described in [SECURITY.md](SECURITY.md).

## Requirements for acceptable contributions

- **Language:** all committed documentation and code comments are in English.
- **License:** contributions are licensed under the Prosperity Public
  License 3.0.0 (see below for the exact terms your contribution is
  submitted under); new source files
  carry the SPDX header
  (`Copyright (C) 2026 Suleimanov Roman Muzafeddinovich and contributors` /
  `SPDX-License-Identifier: LicenseRef-Prosperity-3.0.0`).
- **Tests:** new features and bug fixes come with tests. `go test ./...`
  and `pnpm test` in `apps/tma` and `packages/core` must pass.
- **CI green:** gofmt, golangci-lint, vue-tsc typecheck, and the test
  suites are enforced in CI.
- **No content storage:** no database, no user content on disk. The only
  per-user records are the traffic counters described in the architecture
  overview. `initData` is checked in memory and never logged.
- **End-to-end encryption:** keys never reach the server.
- **Docs stay true:** if your change alters API behavior, error codes, WS
  events, routes, or feature status, update the matching doc in the same
  commit or PR.

## Commit style

Small, ordered commits — one logical step each. Describe *why*, not only
*what*.

## Contributor licensing terms

By submitting a contribution (pull request, patch, or suggestion that is
incorporated), you agree that:

1. Your contribution is licensed back to the project on the terms of the
   **Apache License 2.0** — matching the "Contributions Back" clause of
   the Prosperity Public License 3.0.0, so contributing never counts as
   commercial use of the software.
2. You grant the licensor (**Suleimanov Roman Muzafeddinovich**) a
   perpetual, irrevocable, worldwide, non-exclusive right to use,
   sublicense, and relicense your contribution **as part of this project
   under any license terms**.
3. You confirm you have the right to submit the contribution (your own
   work, or properly licensed with attribution preserved).

If you cannot agree to these terms, please open an issue describing the
change instead of a pull request — suggestions are always welcome.
