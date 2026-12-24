# Runtime Architecture and Distributed Server Contracts (GlassDrops)
**Document status:** Architectural specification (Control Plane + Multi-Tier Edge Pools)
**Related documents:** `docs/concept.md`, `docs/monetization.md`

---

## 1. Key Architectural Decision (Frontend vs Backend)

### No Module Federation
Unlike the multi-runtime architecture of `OpenGlass`, the Telegram Mini
App **GlassDrops** uses a **single optimized SPA bundle (`apps/tma` +
`packages/core`)** served from a static CDN (Cloudflare Pages / Caddy).
* **Rationale:** Minimizing cold-start time in mobile WebView (<300 ms),
  no overhead of loading `remoteEntry.js`, and no CORS/caching problems
  across subdomains.
* **Logic split:** the monorepo is preserved (`pnpm workspaces`):
  `packages/core` contains the pure engine (Web Crypto, WebRTC, SAS,
  chunk state machine), while `apps/tma` handles UI and adaptation to
  `@twa-dev/sdk`. Server pool selection and feature unlocking happen
  **at runtime** through a signed session token (`Edge Token`).

---

## 2. Server Cluster Topology (Tier Isolation)

The infrastructure is divided into a **Control Plane** and **Isolated
worker pools (Data Plane / Edge Nodes)**, so that free traffic cannot
affect the stability of paying users.

```text
                        [Telegram Mini App (Unified SPA)]
                                        │
                        1. POST /api/v1/rooms (initData)
                                        ▼
                      ┌───────────────────────────────────┐
                      │      Control Plane (Gateway)      │
                      │  - Telegram initData validation   │
                      │  - Tier check (bbolt/Redis)       │
                      │  - Telegram Stars payments        │
                      │  - Routing and JWT issuance       │
                      └─────────────────┬─────────────────┘
                                        │ (Issues ws_url + edge_token)
            ┌───────────────────────────┼───────────────────────────┐
            ▼ (Tier: Free)              ▼ (Tier: Pass 24h)          ▼ (Tier: Pro)
┌───────────────────────┐   ┌───────────────────────┐   ┌───────────────────────┐
│   Free Edge Pool      │   │   Pass24 Edge Pool    │   │    Pro Edge Pool      │
│ (Cheap VPS, 2GB RAM)  │   │ (Mid VPS, 4-8GB RAM)  │   │ (High-Perf VPS + R2)  │
│ - RAM relay only      │   │ - RAM up to 1 GB      │   │ - S3 Presigned URLs   │
│ - Limit 50 MB / 15m   │   │ - S3 Fallback (24h)   │   │ - Limit 4 GB / 14d    │
│ - Hard OOM threshold  │   │ - Up to 20 downloads  │   │ - Up to 100 downloads │
└───────────────────────┘   └───────────────────────┘   └───────────────────────┘
```

### Node roles:
1. **Control Plane (`api.glassdrops.app`):**
   * Does not accept heavy traffic or files.
   * Validates `initData`, checks the user hash `SHA256(user_id + salt)`
     in the subscription store, processes Telegram Stars payments, and
     keeps the registry of active rooms (`room_id -> node_url`) so that
     **a receiver following a link knows exactly which server to connect to**.
   * Collects health telemetry (Healthcheck / Load Score) from Edge nodes
     every 5 seconds for proportional balancing within each pool.
2. **Free Edge Pool (`free-eu1.glassdrops.app`, ...):**
   * Cheap VPS with limited RAM. Operate purely in memory (`sync.Map`).
     When RAM fills to 70%, the node reports `status: overloaded` to the
     Control Plane and switches new clients to `P2P-only` mode.
3. **Pass 24h Edge Pool (`pass-eu1.glassdrops.app`, ...):**
   * Dedicated mid-tier nodes. Provide guaranteed bandwidth and access to
     a temporary S3 bucket (TTL 24 hours) for one-off 75 ⭐ purchases.
4. **Pro Edge Pool (`pro-eu1.glassdrops.app`, ...):**
   * High-performance nodes with minimal CPU/RAM utilization, dedicated
     TURN server (`coturn`), and Cloudflare R2 integration (TTL up to
     14 days, 4 GB limit, permanent rooms with PIN).

---

## 3. Interaction Scheme (Sequence Flow)

### A. Room creation (Sender)
1. **Frontend -> Control Plane:** `POST /api/v1/rooms` with header
   `X-Telegram-Init-Data` and desired parameters (`size_bytes`,
   `ttl_seconds`, `max_downloads`).
2. **Control Plane:**
   * Verifies the `initData` signature and determines the tier
     (`free` | `pass24` | `pro`).
   * Validates whether the requested parameters fit the tier limits (if
     not — returns `402 Payment Required` with a trigger for Fake Door /
     Stars purchase).
   * Selects the least-loaded node from the matching pool (e.g.
     `pro-eu1.glassdrops.app`).
   * Generates a short-lived **Edge JWT** (signed with the Control Plane
     private key, TTL 15 min) embedding `room_id`, `role: creator`,
     `tier` and hard limits.
   * Stores the `room_id -> pro-eu1.glassdrops.app` mapping in a fast KV
     cache (Redis / in-memory with replication).
3. **Control Plane -> Frontend:** Returns the runtime configuration
   (`ws_url`, `edge_token`, `limits`).
4. **Frontend -> Edge Node:** Opens a WebSocket connection
   `wss://pro-eu1.glassdrops.app/ws?token=<edge_token>` and starts the
   transfer (P2P signaling, RAM chunks, or a Presigned URL request for S3).

### B. Joining via link (Receiver)
1. The receiver opens
   `t.me/glassdrops_bot/app?startapp=r_<room_id>#<client_e2e_key>`.
2. **Frontend -> Control Plane:** `GET /api/v1/rooms/r_<room_id>/resolve`
   with `X-Telegram-Init-Data`.
3. **Control Plane:** Looks up which node hosts the `room_id`, checks
   whether the download limit is exhausted, and issues the receiver the
   `ws_url` of the correct node + an `edge_token` with `role: receiver`.
4. **Frontend -> Edge Node:** Connects directly to the correct node
   (`free`, `pass24` or `pro`), verifies the SAS code and retrieves the
   data.

---

## 4. Contracts between Frontend, Control Plane and Edge Nodes

### 4.1. HTTP REST API (Control Plane: `api.glassdrops.app`)

#### `POST /api/v1/rooms` — Drop initialization
**Request Headers:** `X-Telegram-Init-Data: <raw_init_data>`
**Request Body:**
```json
{
  "mode": "hybrid",
  "requested_size": 104857600,
  "requested_ttl": 86400,
  "max_downloads": 1,
  "is_permanent": false
}
```
**Response `200 OK` (Success):**
```json
{
  "room_id": "r_8f92a1b4",
  "tier": "pass24",
  "runtime": {
    "ws_url": "wss://pass-eu1.glassdrops.app/ws",
    "edge_token": "eyJhbGciOiJFZERTQSIs...",
    "transport_strategy": ["webrtc", "s3_presigned"],
    "ice_servers": [
      { "urls": "stun:stun.glassdrops.app:3478" },
      { "urls": "turn:turn-pass.glassdrops.app:5349", "username": "...", "credential": "..." }
    ]
  },
  "enforced_limits": {
    "max_size_bytes": 1073741824,
    "max_ttl_seconds": 86400,
    "max_downloads": 20,
    "watermark_enabled": false
  }
}
```
**Response `402 Payment Required` (Beyond free tier / Fake Door):**
```json
{
  "error": "TIER_LIMIT_EXCEEDED",
  "reason": "FILE_TOO_LARGE",
  "current_tier": "free",
  "required_tier": "pass24",
  "offer": {
    "product_id": "pass_24h",
    "price_stars": 75,
    "status": "coming_soon"
  }
}
```

#### `GET /api/v1/rooms/{room_id}/resolve` — Node lookup by receiver
**Response `200 OK`:**
```json
{
  "room_id": "r_8f92a1b4",
  "tier": "pass24",
  "runtime": {
    "ws_url": "wss://pass-eu1.glassdrops.app/ws",
    "edge_token": "eyJhbGciOiJFZERTQSIs..."
  }
}
```

#### `POST /api/v1/waitlist/vote` — Anonymous feature vote (Fake Door)
**Request Body:**
```json
{
  "feature_tag": "pass24_big_file"
}
```
**Response `204 No Content`**

---

### 4.2. Edge JWT Contract (Stateless authorization on worker nodes)
Worker nodes (`free`, `pass24`, `pro`) **do not need access to the
subscription database**. They trust the cryptographic signature
(EdDSA / RS256) of the token issued by the Control Plane:
```json
{
  "sub": "sha256_user_hash",
  "rid": "r_8f92a1b4",
  "role": "creator",
  "tier": "pro",
  "max_bytes": 4294967296,
  "ttl_sec": 1209600,
  "max_dl": 100,
  "allow_s3": true,
  "exp": 1735045000
}
```

---

### 4.3. WebSocket Protocol (Frontend <-> Edge Node)
A single JSON envelope for control events and binary frames
(`opcode 0x02`) for RAM chunk transfer:

```json
{
  "type": "SIGNAL_OFFER | SIGNAL_ANSWER | SIGNAL_ICE | SAS_COMMIT | S3_INIT_UPLOAD | CHUNK_ACK | ROOM_BURNED",
  "room_id": "r_8f92a1b4",
  "payload": {}
}
```

* **`S3_INIT_UPLOAD` (only for `allow_s3: true` on `pass24` and `pro`
  nodes):**
  * The client requests permission to upload an encrypted blob.
  * The Edge Node verifies `size <= claims.max_bytes` and returns a
    `presigned_put_url` to Cloudflare R2. The file uploads directly from
    the client to R2, bypassing Edge node traffic.
* **`Binary frame (RAM-Relay for Free and quick drops)`:**
  * Header format (first 12 bytes of the frame):
    `[4 bytes: ChunkIndex (uint32)] [4 bytes: TotalChunks (uint32)] [4 bytes: PayloadCRC32] [N bytes: AES-GCM Encrypted Data]`.
  * The Edge Node checks the total uploaded bytes against
    `claims.max_bytes` and the global RAM limit.
* **`ROOM_BURNED`:**
  * Sent to all room participants when `max_dl` is exhausted or the TTL
    expires, after which the Edge Node zeroes the buffer in memory
    (`clear(bytes)`) and closes the WS connections.

---

### 4.4. Internal Contract: Edge Node -> Control Plane (Telemetry & Balance)
Every 5 seconds each worker node sends a heartbeat to the Control Plane's
internal endpoint (`POST /internal/v1/nodes/heartbeat`, protected by
`X-Node-Secret`):
```json
{
  "node_id": "free-eu1",
  "pool": "free",
  "public_ws_url": "wss://free-eu1.glassdrops.app/ws",
  "active_rooms": 142,
  "ram_used_bytes": 943718400,
  "ram_limit_bytes": 1503238553,
  "accepting_ram_relays": true
}
```
The Control Plane uses `ram_used_bytes / ram_limit_bytes` and
`active_rooms` for **weighted least-loaded routing** of new rooms across
the servers inside each pool.
