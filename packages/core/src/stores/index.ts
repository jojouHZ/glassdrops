// Copyright (C) 2026 GlassDrops contributors
// SPDX-License-Identifier: AGPL-3.0-only

// Session state surface. Ephemeral drop-session stores (no persistence,
// no history — zero-persistence invariant) land with the engine in S2-S5.

/** Lifecycle status of a drop session. */
export type DropSessionStatus =
  | "connecting"
  | "verifying"
  | "transferring"
  | "done"
  | "burned";
