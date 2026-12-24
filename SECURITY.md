# Security Policy

GlassDrops is a zero-persistence, end-to-end-encrypted file transfer tool
inside Telegram. We take vulnerability reports seriously — especially
anything touching the E2EE engine, signaling, the RAM relay, Telegram
`initData` validation, or the anti-abuse system.

## Reporting a vulnerability

**Do not open a public issue for security reports.**

Report via GitHub's private
[security advisory](https://github.com/jojouHZ/glassdrops/security/advisories/new)
form — include a description, affected version/commit, and
reproduction steps. A dedicated security mailbox lands with the public
release; until then advisories are the channel.

We aim to acknowledge within 72 hours and give a severity assessment
within a week. If the report is confirmed we will coordinate a fix and
a disclosure timeline with you; credit is given in the release notes
unless you prefer to stay anonymous.

## Scope

- **In scope:** E2EE implementation (ECDH, AES-GCM, SAS verification),
  WebSocket signaling integrity, edge token validation (HMAC/EdDSA),
  Telegram `initData` signature checks, RAM relay isolation between rooms,
  TTL/burn correctness (zero-trace guarantees), rate limiting and
  anti-abuse bypasses, the bot surface (inline mode, deeplinks).
- **Out of scope:** vulnerabilities in Telegram clients themselves,
  Cloudflare infrastructure, social engineering without a technical
  component, attacks requiring physical access to a user's unlocked device.

## Cryptographic posture

- Keys never leave the client: relay-mode decryption keys live only in the
  `#fragment` of drop links; P2P sessions use ECDH with SAS verification.
- The server handles ciphertext only (zero-knowledge) and holds it in RAM
  with hard TTLs (zero-persistence); payload bytes are zeroed on burn.
- Please report even theoretical weaknesses in this posture — SAS binding,
  fragment leakage, key reuse — with the same priority as live exploits.
