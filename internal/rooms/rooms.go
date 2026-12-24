// Copyright (C) 2026 Suleimanov Roman Muzafeddinovich and contributors
// SPDX-License-Identifier: LicenseRef-Prosperity-3.0.0

// Package rooms will hold the ephemeral room manager: sync.Map storage with hard TTL, atomic RAM accounting and the janitor that zeroes buffers (zero-trace teardown). Implemented in S3 per concept.md 3.3 — no persistence of any kind.
package rooms
