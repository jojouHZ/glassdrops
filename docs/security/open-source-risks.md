# Open-Source Risk Register and Mitigations

**Status:** binding security requirements — referenced by the roadmap and
enforced per-slice. Owner-supplied risk analysis, adopted 2026-12-24.
**Philosophy:** the code is public (Prosperity 3.0.0, source-available), so security must never depend
on secrecy of the code — only on secrecy of keys and correctness of
validation. Obscurity measures below are speed bumps for commodity abuse,
not the primary defense; each entry names the real defense honestly.

---

## R1 — Anti-abuse limit bypass through exact thresholds

**Risk:** an attacker reads exact rate-limit values in the public code
(e.g. "5 drops per hour") and writes a script that presses just below the
threshold or emulates the client's behavior.

**Mitigations (binding):**

1. **Never hardcode anti-abuse parameters.** Rate-limit values, antifraud
   weights, strike thresholds, report-quorum numbers and any stop-word
   lists live in environment configuration (`GLASSDROPS_*` env vars) with
   code-level defaults that are deliberately coarse. Operators can tighten
   without a redeploy and without publishing their exact posture.
   — *Slice S7 task.*
2. **Honest note:** this is a speed bump, not a wall — a determined
   attacker measures the limits empirically anyway. The real defense is
   robust enforcement (R3 hardening) plus the auto-quarantine algorithm,
   which works regardless of whether thresholds are known.

## R2 — Secret leakage in commits

**Risk:** accidentally committed bot token, Edge JWT signing key, or the
`salt` used for hashing `tg_user_id` (its secrecy is what makes the
hashes anonymous).

**Mitigations (binding):**

1. Secrets exist only in `.env` — gitignored, never committed; `.env.example`
   documents variable names without values. — *done since S1.*
2. **GitHub Secret Scanning + Push Protection enabled on the repo**
   (2026-12-24); dependabot security updates enabled. Validity checks are
   unavailable on this repo plan — noted, not hidden.
3. **Blocking gitleaks job in CI** (advisory is not acceptable for a bot
   token). — *done (post-S1 infrastructure).*
4. **Deploy-time key generation:** the EdDSA Edge-JWT keypair and the
   user-id salt are generated at deploy/first-boot, never stored in the
   repo or in git history; rotation procedure documented.
   — *Slice S4 (key design) and S8 (deploy tooling) tasks.*
5. Any suspected leak = immediate revocation and rotation, documented in
   `SECURITY.md` response process.

## R3 — Vulnerability hunting in the WS/binary parser

**Risk:** researchers and bots study the binary WebSocket frame handling
publicly and look for panic (crash) or memory-corruption/memory-leak
vectors — the RAM relay is exactly the kind of parser attackers fuzz.

**Mitigations (binding):**

1. **Strict size validation before any allocation:** chunk count, chunk
   index, payload length and cumulative room bytes are validated against
   Edge-JWT `max_bytes` claims and hard protocol caps *before* a single
   byte is buffered. No allocation sized by untrusted input.
   — *Slice S3 task, reviewable invariant.*
2. **`recover()` in every WebSocket goroutine** as a last-resort net —
   a panicking connection must never take down the process or other
   rooms. Honest note: `recover()` is the net, not the fix — validation
   prevents panics; the net only limits blast radius. — *Slice S3 task.*
3. **Fuzz targets in CI** (the post-S1 slot activates automatically):
   binary chunk-frame parser, WS envelope JSON parser — 10s+ per target
   per run, mirroring the openglass pipeline. — *Slice S3 task.*
4. golangci-lint with gosec + CodeQL go analysis — *already in CI.*
5. Upload timeout enforcement (60s anti-abuse spec) bounds memory
   hostage-taking. — *Slice S3/S7.*

## R4 — Client spoofing (frontend cloning)

**Risk:** anyone can build a modified client against the public protocol
and use the free API server — bypassing the TMA's UI-level restrictions.

**Mitigations (binding):**

1. **Mandatory `Telegram.WebApp.initData` HMAC-SHA256 validation on every
   control-plane request** — requests that did not originate inside a
   genuine Telegram client are rejected. — *Slice S4 core task (already
   planned, now binding with this rationale).*
2. **Honest note:** initData proves the request passed through Telegram,
   not through *our* Mini App — a clone using a different bot's initData
   or replayed inside Telegram would not be caught by this alone. The
   layered defense is: initData validation + server-side enforcement of
   all limits (never trust the client) + behavioral anti-abuse (R1) +
   auto-quarantine on reports. UI restrictions are never security boundaries.
3. Every limit is enforced server-side from Edge-JWT claims, so a cloned
   client gains nothing a legitimate client could not do. — *S3/S4 design
   invariant.*

---

## Enforcement

- These requirements are acceptance-criteria level for the named slices —
  a slice without them is not `done`.
- `security_agent` audits each relevant slice diff against this register.
- New risks discovered during development are appended here before the
  slice report, not after release.
