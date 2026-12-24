// Copyright (C) 2026 GlassDrops contributors
// SPDX-License-Identifier: AGPL-3.0-only

// Package relay will hold the encrypted RAM-relay fallback: binary chunk framing ([chunkIndex][totalChunks][crc32][AES-GCM payload], per runtime-topology.md 4.3), upload timeouts and size-mismatch enforcement against Edge JWT claims. Implemented in S3.
package relay
