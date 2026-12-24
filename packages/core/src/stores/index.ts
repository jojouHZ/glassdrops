// Copyright (C) 2026 Suleimanov Roman Muzafeddinovich and contributors
// SPDX-License-Identifier: LicenseRef-Prosperity-3.0.0

// Session state surface. Ephemeral drop-session stores (no persistence,
// no history — zero-persistence invariant) land with the engine in S2-S5.

/** Lifecycle status of a drop session. */
export type DropSessionStatus =
  | "connecting"
  | "verifying"
  | "transferring"
  | "done"
  | "burned";
