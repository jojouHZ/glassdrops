// Copyright (C) 2026 GlassDrops contributors
// SPDX-License-Identifier: AGPL-3.0-only

// Package tgauth will hold Telegram initData validation: HMAC-SHA256 signature verification against the bot token, strictly in RAM — initData is never persisted or logged (152-FZ/zero-persistence invariant). Implemented in S4.
package tgauth
