# Anti-Spam, Auto-Moderation and Admin Dashboard (GlassDrops)
**Document status:** Architectural specification of autonomous protection
and observability
**Related documents:** `docs/concept.md`, `docs/monetization.md`,
`docs/architecture/runtime-topology.md`

---

## 1. Autonomous Protection Principles (Zero-Touch Moderation)

Since **GlassDrops** operates on Zero-Persistence (no stored files or
correspondence) and E2EE (the server cannot see the content of
transferred data), moderation and abuse protection are built on
**behavioral limits, cryptographic hashes, and automatic quarantine on
reports** — without manual intervention by the owner and without
violating 152-FZ.

---

## 2. Spam and Abuse Countermeasures (Rate-Limiting & Anti-Abuse)

### 2.1. Multi-Level Rate-Limiting (Control Plane + Edge)
All counters are kept in fast RAM (or Redis with TTL) keyed by the
anonymized `user_hash = SHA256(tg_user_id + salt)` and `/24` subnet
(no raw IPs written to disk):

| Level / Action | **Free** | **Pass 24h** | **Pro** | Action on exceed |
| :--- | :--- | :--- | :--- | :--- |
| **Room creation per hour** | Max **10** | Max **30** | Max **100** | `429 Too Many Requests` + Pro upgrade offer |
| **Simultaneous active rooms** | Max **2** | Max **5** | Max **20** | Oldest session auto-closed or rejection |
| **Wrong `room_id` / PIN attempts** | Max **5 / 10 min** | Max **5 / 10 min** | Max **5 / 10 min** | Temporary `user_hash` ban for 30 min (bruteforce protection) |
| **Inline bot requests** | Max **15 / min** | Max **30 / min** | Max **60 / min** | Excess requests ignored at bot level |

### 2.2. RAM Relay Flood and "Eternal" Upload Protection
* **Upload Timeout:** if a sender opens a room in RAM-Relay mode but does
  not finish uploading chunks within **60 seconds**, the room is forcibly
  destroyed (`ROOM_BURNED`) so bots cannot hold allocated memory hostage.
* **Size-mismatch protection:** the server strictly compares the actual
  volume of incoming binary frames against the declared `max_bytes` in
  the Edge JWT. Exceeding it by even 1 byte — instant WebSocket
  disconnect.

### 2.3. Account-Age Filtering (Anti-Bot)
* When parsing `Telegram.WebApp.initData`, the `user.id` is checked. If
  the account was registered very recently (fresh Telegram ID range), the
  `Free` tier gets a reduced starting limit (**3 drops per hour** for the
  first 24 hours of use) to cut off fresh account farms.

---

## 3. Automatic Response to Reports (Abuse & Quarantine)

To prevent the service being used for mass distribution of malware or
illegal content via public links (especially in multi-download `1 -> N`
modes), a **"Report" (`Report Abuse`)** button is built into the drop
receiving screen.

### 3.1. Automatic Quarantine Algorithm (no admin involved)
1. **Filing a report:** the receiver taps "Report" -> chooses a reason
   (`Spam / Phishing`, `Malicious file`, `Illegal content`).
2. **Unique vote counting:** the Control Plane records the report in the
   room's RAM, keyed by
   `reporter_hash = SHA256(tg_user_id + room_id + salt)` (one user = at
   most 1 report per room).
3. **Trigger thresholds (Auto-Burn):**
   * **For public/group drops (`max_downloads > 1`):** upon reaching
     **3 unique reports** (or reports from >20% of downloaders) the room
     instantly moves to `QUARANTINED` status, the file/buffer is
     immediately deleted from RAM or S3 (`DeleteObject`), and the link
     stops opening.
   * **For 1-on-1 drops (`max_downloads == 1`):** the file burns after
     the first opening anyway, so the report increments the creator's
     **strike counter (`abuse_score`)** (`creator_hash`).
4. **Creator strike system (`Shadowban / Auto-Ban`):**
   * `abuse_score >= 3` within 24 hours -> the creator gets an automatic
     **24-hour cooldown on creating new rooms** (the UI shows a neutral
     limit-restriction message).
   * `abuse_score >= 7` -> automatic blocking of `creator_hash` in
     `bbolt` (paid Pro subscriptions are voided without refund for gross
     violations, per the terms of service).

### 3.2. Report API Contract
`POST /api/v1/rooms/{room_id}/report`
**Request Headers:** `X-Telegram-Init-Data: <raw_init_data>`
**Request Body:**
```json
{
  "reason": "malware | spam | illegal | other"
}
```
**Response `200 OK`:**
```json
{
  "status": "accepted",
  "room_burned": true
}
```

---

## 4. Admin Dashboard and Telegram Digest (Owner Observability)

The owner does not need a separate web admin panel with complex auth. All
observability works right inside the same Telegram bot in a private chat
with `ADMIN_TELEGRAM_ID` (set in `.env`).

### 4.1. Daily Auto-Digest (every 24 hours at 10:00)
A background goroutine in the Control Plane collects aggregated atomic
metrics for the day (no personal data stored) and sends one structured
message:

```text
📊 GlassDrops — 24h Digest (24.12.2026)

🚀 Activity and virality:
• Drops created: 1 420 (+18% vs yesterday)
• Unique users: 2 150 (New: 640)
• K-factor (receivers per drop): 1.34

⚡ Transport and load:
• Direct P2P (WebRTC): 980 (69%)
• RAM-Relay (Free): 410 (29%)
• S3 Encrypted (Pass/Pro): 30 (2%)
• Free pool RAM peak: 61% (890 MB / 1.45 GB)

💎 Monetization and Fake Door (demand):
• Daily revenue: 1 125 ⭐ (~1 460 ₽)
  └ Pass 24h (75 ⭐): 7 pcs.
  └ Pro 1 mo (399 ⭐): 1 pc.
  └ Tip Jar (25 ⭐): 8 pcs.
• "Coming soon" clicks (Waitlist):
  └ File >50 MB: 84 clicks
  └ Share-to-chat (1->N): 41 clicks
  └ Permanent desk (Pro): 29 clicks

🛡️ Security:
• Auto-ban on reports (Auto-Burn): 2 rooms
• 429 Rate-Limit rejections: 115 requests
• Node status: 🟢 api | 🟢 free-eu1 | 🟢 pro-eu1
```

### 4.2. Critical Push Alerts (instantly in Telegram)
The bot sends an out-of-band notification to the owner in only 4 critical
situations:
1. **Node Down:** an Edge server has not sent a heartbeat for more than
   15 seconds.
2. **RAM High Watermark:** RAM consumption on any node exceeded **85%**
   (the switch to `P2P-only` triggered).
3. **Abuse Spike:** more than 5 room auto-bans in the last 10 minutes
   (sign of a spam attack).
4. **Cha-Ching:** optional notification on purchase of `Pro` for 399 ⭐
   or the yearly subscription for 2 990 ⭐.

### 4.3. Management commands in the bot chat (only for `ADMIN_TELEGRAM_ID`)
* `/stats` — forced output of the current 24h digest and node uptimes.
* `/nodes` — list of active Edge pools with current RAM load and room
  counts.
* `/drain <node_id>` — soft removal of a node from balancing (new rooms
  are not routed to it, existing ones live out their TTL) before a server
  update.
* `/fake_door_stats` — detailed breakdown of votes for future paid
  features.
