// Copyright (C) 2026 Suleimanov Roman Muzafeddinovich and contributors
// SPDX-License-Identifier: LicenseRef-Prosperity-3.0.0

// Package ws will hold the WebSocket hub: signaling for SDP/ICE (WebRTC P2P setup), the JSON envelope protocol (SIGNAL_OFFER/SIGNAL_ANSWER/SIGNAL_ICE/SAS_COMMIT/CHUNK_ACK/ROOM_BURNED) and resync on brief disconnects. Implemented in S3 per runtime-topology.md 4.3.
package ws
