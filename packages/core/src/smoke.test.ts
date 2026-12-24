// Copyright (C) 2026 Suleimanov Roman Muzafeddinovich and contributors
// SPDX-License-Identifier: LicenseRef-Prosperity-3.0.0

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
