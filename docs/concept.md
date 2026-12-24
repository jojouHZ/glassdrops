# Project Concept: GlassDrops (Telegram Mini App)
**Base codebase:** `OpenGlass` (Go + WebSocket Hub + Vue 3 + Vite)
**Delivery format:** Telegram Mini App (TMA) + Telegram Bot (Inline Mode)
**Storage model:** Zero-Persistence / RAM-Only (no on-disk database)
**Strategic role:** Fast B2C spin-off and viral awareness driver for the
main **OpenGlass** project

---

## 1. Idea and Value Proposition

**GlassDrops** (by OpenGlass) is a tool inside Telegram for instant,
end-to-end-encrypted (E2EE) transfer of files of any size, passwords and
secrets between people and devices — without leaving traces in the
Telegram cloud or on third-party servers.

### Problems the product solves:
1. **No E2EE on Telegram Desktop:** Telegram secret chats only work on
   mobile devices. GlassDrops brings encryption and self-destructing data
   (view-once) to Telegram Desktop, Web and Mobile.
2. **Bypassing compression and limits:** transfer heavy files and media
   without compression, directly between devices (P2P WebRTC) or streamed
   through a RAM relay — without polluting the cloud or Saved Messages.
3. **Convenient cross-device clipboard:** instantly pass links, tokens,
   archives and photos between PC and smartphone in one tap.
4. **Zero entry barrier:** no registration, no app installs, no browser
   redirects — everything opens on top of the current Telegram chat.
5. **Synergy with OpenGlass:** every drop in a chat and the Mini App
   footer act as a native showcase of OpenGlass technology
   ("Powered by OpenGlass E2EE Engine"), driving organic traffic and
   contributors to the main repository.

---

## 2. Legal Cleanliness and Compliance

The project is designed to **avoid** strict regulation and moderation
barriers:
* **152-FZ (Personal Data):** no persistent database (PostgreSQL removed).
  `Telegram.WebApp.initData` is used exclusively in RAM for cryptographic
  signature verification (HMAC-SHA256) against request forgery and is
  never written anywhere. Web server logs are anonymized (no IP addresses).
* **ORI registry / messenger status:** the service has no profiles,
  contact lists, user search or message history. The product is a transit
  channel (session-scoped P2P/Relay tool).
* **App Store / Google Play:** the app runs inside Telegram WebView. No
  store review, no encryption declarations (ERN/CCATS), no store
  commissions.

---

## 3. System Architecture (Rebuilding OpenGlass)

### 3.1. What we remove from OpenGlass:
* `PostgreSQL` and all SQL migrations.
* Email registration, invite generation, the `ogadmin` utility.
* The public layer (chat lists, contacts, online statuses, message history).

### 3.2. What we reuse and adapt:
* **Go monolith (`cmd/server`, `internal/`):** WebSocket hub, ephemeral
  room logic, `resync` mechanism for brief connection drops.
* **Private layer (`02-private-layer`):** ephemeral key generation (ECDH),
  client-side encryption (AES-GCM via Web Crypto API), SAS verification
  (emoji/word comparison on two screens), `view-once burn` and
  `zero-trace teardown` logic.
* **Frontend (`packages/core`, `apps/pwa` -> `apps/tma`):** UI Kit, design
  tokens (adapted to `--tg-theme-*`), session state management.

### 3.3. Data Flow Diagram (Hybrid Transport)

```text
[Sender (TMA)] ◄──── 1. WS Signaling (SDP / SAS) ────► [Go Server (RAM Only)]
        │                                                             │
        ├─────────── 2A. Direct P2P (WebRTC DataChannel) ─────────────┤ (Priority: >2 GB, zero server load)
        │                                                             │
        └─────────── 2B. Encrypted RAM Stream (Fallback) ─────────────┘ (If NAT blocks P2P or receiver offline)
                                                                      │
[Receiver (TMA)] ◄──── 3. WebApp.downloadFile / Decrypt ──────────────┘
```

1. **Priority 1 — WebRTC DataChannel (P2P):** if both parties are online
   in the Mini App, the browsers establish a direct connection. The Go
   server only relays SDP offers and ICE candidates. Files of any size
   travel directly between devices.
2. **Priority 2 — Encrypted RAM-Relay (Fallback & Async):** if WebRTC
   doesn't come up within 2.5 seconds (mobile WebView quirks or a strict
   NAT), or the receiver opens the link later:
   * The file is chunked in the sender's browser and encrypted with a
     symmetric key (the key is embedded in the link `#fragment` or
     transmitted via ECDH and **never reaches the server**).
   * Encrypted chunks are held in a `sync.Map` in the Go server's RAM
     with a hard TTL (15 minutes by default).
   * Immediately after the receiver downloads (`view-once`) or the TTL
     expires, the janitor (ticker every 5 sec) wipes the bytes in memory
     (`zero-trace`).

---

## 4. Telegram WebView Specifics

For stable operation inside Telegram on iOS, Android and Desktop, the
architecture accounts for:
* **File downloads (`WebApp.downloadFile`):** in mobile WebView the
  standard `<a download>` with `Blob URL` is unreliable. For downloading
  from the RAM relay the backend serves a one-time encrypted/streaming
  download token through the native `Telegram.WebApp.downloadFile` method
  (or streaming with correct `Content-Disposition` headers).
* **Protection against accidental closing:** during an active transfer or
  while waiting for a peer, `WebApp.enableClosingConfirmation()` is
  invoked.
* **Telegram theme integration:** Vue 3 design tokens map to Telegram CSS
  variables (`--tg-theme-bg-color`, `--tg-theme-button-color`, etc.) for
  a native look.

---

## 5. User Stories

### Scenario 1: Quickly sending a file/secret to a friend in chat (Inline Mode)
1. In any Telegram dialog the user types `@glassdrops_bot` (or taps the
   Mini App launch button).
2. The TMA sheet opens. The user drags in a file (archive, uncompressed
   video) or pastes a password text.
3. Selects a mode: **"Live bridge (P2P)"** or **"Self-destruct after
   opening (15 min)"**.
4. Taps **"Send to chat"** — via `switchInlineQuery` a card is inserted
   into the conversation with a launch button using the deeplink
   `t.me/glassdrops_bot/app?startapp=<room_id>#<decryption_key>`.
5. The receiver taps the button; in P2P mode both see the same SAS code
   (e.g.: `🦊 🚀 🌵`); the file downloads and the session is destroyed.

### Scenario 2: "My Desk" (cross-device between PC and smartphone)
1. The user opens the Mini App simultaneously on Telegram Desktop and on
   the phone.
2. Taps **"Link my devices"** — a QR code (or a short 6-digit PIN)
   appears on the PC.
3. Scans the QR with Telegram's built-in scanner
   (`WebApp.showScanQrPopup`) from the phone.
4. The devices link into a single bidirectional clipboard: text, links
   and files can be instantly thrown from screen to screen without
   polluting Saved Messages.

---

## 6. MVP Launch Plan (4 stages)

1. **Stage 1 (Base cleanup — 2–3 days):** Cut PostgreSQL, registration
   and public chats out of `OpenGlass`. Keep the WS hub and the private
   layer cryptographic module.
2. **Stage 2 (Relay core and TMA Auth — 3–4 days):** Implement in Go a
   `sync.Map` room manager with a hard memory limit (OOM protection),
   `initData` verification, and a basic bot with `inline_query`.
3. **Stage 3 (UI/UX in Telegram — 4–5 days):** Build the Drop-zone screen
   in Vue 3 wired to `@twa-dev/sdk`, WebRTC DataChannel and RAM-relay
   fallback. Test downloads on iOS and Android inside the Telegram client.
4. **Stage 4 (Release and seeding):** Deploy on a light VPS, publish the
   case in relevant Discord servers (developers, gamers, crypto/infosec
   communities) and Telegram channels focused on *"E2EE transfer of files
   and secrets right inside Telegram Desktop and Mobile without traces
   (built on OpenGlass)"*.
