// Copyright (C) 2026 GlassDrops contributors
// SPDX-License-Identifier: AGPL-3.0-only

// Package rooms will hold the ephemeral room manager: sync.Map storage with hard TTL, atomic RAM accounting and the janitor that zeroes buffers (zero-trace teardown). Implemented in S3 per concept.md 3.3 — no persistence of any kind.
package rooms
