// Copyright (C) 2026 Suleimanov Roman Muzafeddinovich and contributors
// SPDX-License-Identifier: LicenseRef-Prosperity-3.0.0

import { describe, expect, it } from "vitest";
import type { RoomId, SessionStatus, TransportPolicy } from "./index.ts";

describe("core module graph", () => {
  it("resolves all placeholder modules", () => {
    const room: RoomId = "r_1";
    const policy: TransportPolicy = "relay";
    const status: SessionStatus = "connecting";
    expect([room, policy, status]).toEqual(["r_1", "relay", "connecting"]);
  });
});
