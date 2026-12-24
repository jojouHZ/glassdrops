# Concept Addendum: Branding, Monetization and Infrastructure (GlassDrops)
**Document status:** Fixed product and architectural decisions
**Related document:** `docs/concept.md`

---

## 1. Chosen Positioning and Naming

* **Approved name:** **GlassDrops** (`@glassdrops_bot` / `glassdrops.app`)
  — a direct heir of the **OpenGlass** brand (transparency of open code
  with complete opacity of the transferred data).
* **Promo effect for OpenGlass:**
  * In the Mini App interface (the "About" screen and during SAS key
    verification) and in the footer of free Inline cards, the badge
    **`Powered by OpenGlass E2EE`** is used, linking to the main project's
    repository/channel.
  * A fast GlassDrops release builds audience trust in the OpenGlass
    cryptographic engine before the main messenger fully ships to
    production.
* **Key positioning:** An alternative to cloud drives (Google Drive) and
  messengers right inside Telegram — transfer of files up to 4 GB,
  passwords and media without compression, registration or traces.

---

## 2. Tariff Grid and Monetization Model (Telegram Stars)

Payment is accepted natively through **Telegram Stars** (no need to
register a business entity or connect bank acquiring at launch). Fund
withdrawal — via Fragment (TON).

### Tiers and limits

| Feature | **Free** (Base) | **Pass 24h** *(Anchor)* | **Pro (1 month)** | **Pro (1 year)** |
| :--- | :--- | :--- | :--- | :--- |
| **Price** | **0 ⭐** | **75 ⭐** (~120–160 ₽) | **399 ⭐** (~650–850 ₽) | **2 990 ⭐** (~4 800–6 000 ₽) |
| **Net revenue (~$0.013/⭐)** | 0 ₽ | ~98 ₽ | ~520 ₽ | ~3 900 ₽ |
| **P2P bridge (both online)** | Unlimited size | Unlimited size | Unlimited size | Unlimited size |
| **Async relay / S3** | Up to **50 MB** (RAM) | Up to **1 GB** (S3) | Up to **4 GB** (S3) | Up to **4 GB** (S3) |
| **Drop lifetime (TTL)** | **15 minutes** | **24 hours** | Up to **14 days** | Up to **14 days** |
| **Download limit (1 → N)** | **1** (burns immediately) | Up to **20** via link | Up to **100** via link | Up to **100** via link |
| **Cross-device ("My Desk")** | One-time QR per session | Persistent for 24h | Persistent + own PIN | Persistent + own PIN |
| **Batch sending (folders)** | 1 file / text at a time | Multi-files in archive | Multi-files and folders | Multi-files and folders |
| **Extra password + no watermark** | No | Yes | Yes | Yes |
| **Fair Use (S3 traffic limit)** | — | Up to 20 GB per drop | Up to **100 GB / mo** | Up to **100 GB / mo** |

*Additionally:* the successful-delivery screen carries an impulse donation
button — **Tip Jar ("Help pay for the server — 25 ⭐")**.

### Contextual Paywall (purchase offer triggers)
1. **Heavy file (>50 MB) or offline receiver:** offer to buy the one-off
   `Pass 24h` pass for **75 ⭐** to upload to the encrypted S3 cloud.
2. **Sending to a group chat (`chat_type: group / supergroup`):** offer
   to open access for all chat members (up to 20–100 people) instead of
   the "first come first served" mode.
3. **Regular cross-device use (3+ QR scans per week):** offer to pin a
   personal permanent desk with a PIN code in the `Pro` tier for
   **399 ⭐/mo**.

---

## 3. Phased Launch Strategy (Fake Door Test)

To avoid spending resources on complex development before demand is
proven, the launch splits into 4 phases:

### Phase 1: Free MVP + Demand Collection (Fake Door)
* A fully working free version launches (`P2P WebRTC` + `RAM relay` up to
  50 MB for 15 min).
* The limit-selection buttons from `Pass 24h (75 ⭐)` and `Pro (399 ⭐)`
  are present in the interface with a **"Coming soon"** label.
* On click, a sheet opens describing the feature with a one-tap button:
  **`🔥 I want this feature (Notify me in the bot)`**.
* **152-FZ compliance when collecting requests:** no email or phone input
  forms. Only the anonymized hash `SHA256(tg_user_id + salt)` and the
  chosen feature tag are written to a local `bbolt` file for statistics.
  The launch notification is sent as a regular bot message to those who
  pressed `/start`.

### Phase 2: Seeding and metrics measurement
* Announcements in Discord servers (developers, gamers, infosec) and
  relevant Telegram channels mentioning the open **OpenGlass**
  architecture.
* Tracked metrics:
  1. **K-factor (virality):** number of unique receivers per created drop.
  2. **P2P vs RAM-Relay ratio:** share of traffic bypassing the server.
  3. **Fake Door click map:** vote distribution between `Pass 24h` and
     `Pro` (and specific features inside them).

### Phase 3: `Pass 24h` launch (75 ⭐)
* When demand is confirmed, Telegram Stars acceptance is enabled for the
  one-off pass.
* Initially, for `Pass 24h` it is enough to raise the RAM limit to
  300–500 MB per paid session (even without wiring S3).

### Phase 4: Scaling and `Pro` launch (399 ⭐)
* External S3 storage (Cloudflare R2) is connected for files up to 4 GB
  for 14 days.
* Monthly (399 ⭐) and yearly (2 990 ⭐) subscriptions open; the server
  is upgraded using the first revenue.

---

## 4. Infrastructure and Unit Economics

### Server location choice
**Decision:** hosting strictly on **foreign servers** (Europe: Germany,
Finland, Netherlands).
* **Reasons:**
  1. Legal isolation (no database localization requirements on RF
     territory, no SORM, no ORI audits).
  2. Low network latency to Telegram's European data centers and
     Cloudflare nodes (1–5 ms).
  3. Cheap outbound traffic (European VPS base plans include 20 TB).

### Cost calculation (at launch and for Pro)

| Component | Configuration | Cost / mo | Purpose |
| :--- | :--- | :--- | :--- |
| **VPS (Main)** | 2 vCPU, 4 GB RAM, 40 GB NVMe, **20 TB traffic** (Hetzner CX23 / similar) | **~€5.50–6.50** (~600–700 ₽) | Go server, WS hub, RAM relay for Free, Telegram Bot, `coturn` (TURN server). |
| **S3 storage (Pro)** | **Cloudflare R2** (10 GB free, then $0.015–0.0185/GB, **egress = $0**) | **$0–5** (~0–500 ₽) | Storage of encrypted Pro files up to 4 GB for 14 days with auto-deletion (Lifecycle Policy). |
| **Domain + SSL** | `.app` / `.io` / `.me` zone + auto-SSL via Caddy | **~$1.50** (~150 ₽) | Mandatory HTTPS for Telegram Mini App and WebRTC. |
| **TOTAL** | — | **~750–1 350 ₽ / mo** | Fully covered by **2–3 Pro subscriptions** (~520 ₽ net each) or 10–14 one-off passes. |

### Guardrails against costs and failures
* **Free egress in S3:** using Cloudflare R2 eliminates cash-flow risk
  when a file is mass-downloaded via one link (up to 100 downloads in
  Pro).
* **Client-Side Encryption for S3:** the browser encrypts the file in
  chunks (AES-GCM) before uploading to R2 via Presigned URL; the
  decryption key is stored only in the link `#fragment` and is never
  transmitted to the Go server or Cloudflare.
* **OOM protection in Go:** atomic `currentRAMUsage` counter with a hard
  threshold of 70% of server RAM; when the limit is reached, new RAM
  drops are temporarily switched to "P2P only" mode.
