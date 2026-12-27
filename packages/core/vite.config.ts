// Copyright (C) 2026 Suleimanov Roman Muzafeddinovich and contributors
// SPDX-License-Identifier: LicenseRef-Prosperity-3.0.0

import { defineConfig } from "vite";

// Library build: the core engine ships as source through the workspace
// during development; the lib build validates that the module graph is
// self-contained and bundler-clean for the single TMA bundle.
export default defineConfig({
  build: {
    lib: {
      entry: "src/index.ts",
      formats: ["es"],
      fileName: "index",
    },
  },
});
