# Security Policy

## Reporting a vulnerability

Do not open a public issue. Use GitHub's
[private security advisory](https://github.com/jojouHZ/ristrel-drop/security/advisories/new)
form with a description, the affected commit and reproduction steps.

We aim to acknowledge within 72 hours and assess severity within a week.
Reporters are credited unless they prefer to stay anonymous.

## Scope

- In scope: encryption and session verification, signaling integrity,
  `initData` validation, TURN credential issuing, isolation between rooms,
  rate limiting.
- Out of scope: Telegram clients, third-party infrastructure, social
  engineering, attacks needing physical access to an unlocked device.

The security properties in the
[architecture overview](docs/architecture/overview.md) are design targets; no
cryptography is implemented yet.
