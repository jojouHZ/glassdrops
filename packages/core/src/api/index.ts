// Copyright (C) 2026 Suleimanov Roman Muzafeddinovich and contributors
// SPDX-License-Identifier: LicenseRef-Prosperity-3.0.0

// Control-plane API surface. Typed clients for POST /api/v1/rooms and
// GET /api/v1/rooms/:id/resolve land in S4; the shapes mirror
// docs/architecture/runtime-topology.md section 4.1.

/** Subscription tier resolved by the control plane. */
export type RoomTier = "free" | "pass24" | "pro";

/** Drop creation mode: live P2P bridge or deferred relay. */
export type DropMode = "hybrid";
