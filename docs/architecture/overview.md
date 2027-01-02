# Architecture overview

Design target. Nothing below is implemented yet except the server health
endpoint and the project skeleton.

## Components

| Component | Role |
|-----------|------|
| Mini App (`apps/tma`, `packages/core`) | Interface, encryption, transfer |
| Server (`cmd/server`) | Authentication, rooms, signaling, TURN credentials |
| TURN server | Relays encrypted WebRTC traffic when no direct path exists |

## Session flow

1. The Mini App sends `Telegram.WebApp.initData`. The server verifies its
   HMAC-SHA256 signature and rejects stale `auth_date` values.
2. The sender creates a room. The invite link carries only the room id:
   `t.me/<bot_username>/app?startapp=<room_id>`. No key is ever put in a link.
3. When both sides are connected, the server passes WebRTC signaling between
   them over WSS.
4. The peers try a direct connection first. If none can be established, the
   server issues short-lived TURN credentials and traffic is relayed.
5. Data flows over an encrypted data channel. The room disappears when the
   session ends.
6. Both sides can compare a short code derived from the session keys. The
   comparison is optional; it is what detects a tampering signaling server.

With a direct connection, the two peers can see each other's network address.

## Data handling

- Files and messages are never written to disk or held by the server for later
  delivery.
- Rooms and rate limits live in memory.
- The only per-user data on disk is traffic counters, stored encrypted under a
  keyed hash of the account id and deleted once they are no longer needed.
- Logs contain no `initData`, request bodies or IP addresses.
- Operational limits are configuration, not code.
- The receiving screen has a **Report** action that ends the session.

## Open questions

- Saving a received file on each Telegram client.
- Practical file size limits inside the WebView.
- Behaviour when the app is moved to the background.
- Wire format for chunks: ordering, integrity and resume.
