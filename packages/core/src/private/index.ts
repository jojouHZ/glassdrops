// Copyright (C) 2026 Suleimanov Roman Muzafeddinovich and contributors
// SPDX-License-Identifier: LicenseRef-Prosperity-3.0.0

// Encryption and session verification. Keys never leave the client.

/** Placeholder brand for key material that must never hit the wire. */
export type ClientOnlyKey = { readonly __clientOnly: unique symbol };
