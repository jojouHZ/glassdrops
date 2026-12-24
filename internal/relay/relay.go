// Copyright (C) 2026 Suleimanov Roman Muzafeddinovich and contributors
// SPDX-License-Identifier: LicenseRef-Prosperity-3.0.0

// Package relay will hold the encrypted RAM-relay fallback: binary chunk framing ([chunkIndex][totalChunks][crc32][AES-GCM payload], per runtime-topology.md 4.3), upload timeouts and size-mismatch enforcement against Edge JWT claims. Implemented in S3.
package relay
