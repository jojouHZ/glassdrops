// Copyright (C) 2026 Suleimanov Roman Muzafeddinovich and contributors
// SPDX-License-Identifier: LicenseRef-Prosperity-3.0.0

import vue from "@vitejs/plugin-vue";
import { defineConfig } from "vite";

// Single optimized SPA bundle — no Module Federation, ever
// (docs/architecture/runtime-topology.md section 1). The bundle guard in
// scripts/verify-mvp-bundle.mjs enforces the invariant in the gate.
export default defineConfig({
  plugins: [vue()],
  build: {
    target: "es2022",
    rollupOptions: {
      output: {
        manualChunks: undefined,
      },
    },
  },
});
