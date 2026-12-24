// Copyright (C) 2026 GlassDrops contributors
// SPDX-License-Identifier: AGPL-3.0-only

import { describe, expect, it } from "vitest";
import type { DropSessionStatus, RoomTier, TransportLeg } from "./index.ts";

describe("core module graph", () => {
  it("resolves all placeholder modules", () => {
    const tier: RoomTier = "free";
    const leg: TransportLeg = "webrtc-p2p";
    const status: DropSessionStatus = "connecting";
    expect([tier, leg, status]).toEqual(["free", "webrtc-p2p", "connecting"]);
  });
});
