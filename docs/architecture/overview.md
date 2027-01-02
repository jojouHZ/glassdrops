# Architecture overview

Design target. Nothing below is implemented yet except the server health
endpoint and the project skeleton.

## Components

| Component | Role |
|-----------|------|
| Mini App (`apps/tma`, `packages/core`) | Interface, encryption, transfer |
| Server (`cmd/server`) | Authentication, rooms, signaling, TURN credentials |
| TURN server | Relays encrypted WebRTC traffic over UDP, TCP and TLS |

## Session flow

1. The Mini App sends `Telegram.WebApp.initData`. The server verifies its
   HMAC-SHA256 signature and rejects stale `auth_date` values.
2. The sender creates a room. The invite link carries only the room id:
   `t.me/ristrel-drop_bot/app?startapp=<room_id>`. No key is ever put in a link.
3. When both sides are connected, the server passes WebRTC signaling between
   them over WSS and issues short-lived TURN credentials.
4. Sessions connect through TURN (`iceTransportPolicy: "relay"`), so peers do
   not learn each other's network addresses.
5. Both sides compare a short authentication string bound to the session's
   keys, which exposes a tampering signaling server.
6. Data flows over an encrypted data channel. The room disappears when the
   session ends.

## Data handling

- No database. Files and messages are never written to disk or held by the
  server for later delivery.
- Rooms and rate-limit counters live in memory and are lost on restart.
- Logs contain no `initData`, request bodies or IP addresses.
- Operational limits are configuration, not code.
- The receiving screen has a **Report** action that ends the session.

## Open questions

- Saving a received file on each Telegram client.
- Practical file size limits inside the WebView.
- Behaviour when the app is moved to the background.
- Wire format for chunks: ordering, integrity and resume.
