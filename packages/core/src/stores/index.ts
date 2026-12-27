// Copyright (C) 2026 Suleimanov Roman Muzafeddinovich and contributors
// SPDX-License-Identifier: LicenseRef-Prosperity-3.0.0

// Session state surface. Nothing is persisted.

/** Lifecycle status of a transfer session. */
export type SessionStatus =
  | "connecting"
  | "verifying"
  | "transferring"
  | "done"
  | "closed";
