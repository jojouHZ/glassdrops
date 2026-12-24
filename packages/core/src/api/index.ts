// Copyright (C) 2026 GlassDrops contributors
// SPDX-License-Identifier: AGPL-3.0-only

// Control-plane API surface. Typed clients for POST /api/v1/rooms and
// GET /api/v1/rooms/:id/resolve land in S4; the shapes mirror
// docs/architecture/runtime-topology.md section 4.1.

/** Subscription tier resolved by the control plane. */
export type RoomTier = "free" | "pass24" | "pro";

/** Drop creation mode: live P2P bridge or deferred relay. */
export type DropMode = "hybrid";
