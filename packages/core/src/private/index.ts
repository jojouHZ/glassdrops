// Copyright (C) 2026 GlassDrops contributors
// SPDX-License-Identifier: AGPL-3.0-only

// E2EE crypto engine surface. ECDH key agreement, AES-GCM chunk
// encryption, SAS verification codes and the file chunker land in S2.
// Keys never leave the client: the server only ever sees ciphertext.

/** Placeholder brand for key material that must never hit the wire. */
export type ClientOnlyKey = { readonly __clientOnly: unique symbol };
