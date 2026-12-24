// Copyright (C) 2026 GlassDrops contributors
// SPDX-License-Identifier: AGPL-3.0-only

// Transport surface. WebRTC DataChannel P2P with the 2.5s fallback timer
// to the encrypted RAM relay lands in S5, built on the WS hub from S3.

/** Transport leg used for a drop transfer. */
export type TransportLeg = "webrtc-p2p" | "ram-relay";
