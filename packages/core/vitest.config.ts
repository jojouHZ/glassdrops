// Copyright (C) 2026 GlassDrops contributors
// SPDX-License-Identifier: AGPL-3.0-only

import { defineConfig } from "vitest/config";

export default defineConfig({
  test: {
    coverage: {
      provider: "v8",
      // Baseline thresholds — intentionally modest on the S1 skeleton.
      // Raised toward the team targets (>75% core, >90% critical paths)
      // as real logic lands from S2 onward.
      thresholds: {
        statements: 50,
        branches: 50,
        functions: 50,
        lines: 50,
      },
    },
  },
});
