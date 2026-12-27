// Copyright (C) 2026 Suleimanov Roman Muzafeddinovich and contributors
// SPDX-License-Identifier: LicenseRef-Prosperity-3.0.0
//
// Single-bundle guard. The TMA ships as ONE optimized SPA bundle:
// no Module Federation, no remoteEntry, no cross-subdomain micro-frontends
// (keeps cold start short in the mobile WebView).
// This script fails the gate if federation artifacts ever reappear.

import { readdirSync, statSync } from "node:fs";
import { join } from "node:path";
import { gzipSync } from "node:zlib";
import { readFileSync } from "node:fs";

const dist = new URL("../dist", import.meta.url).pathname;
const SOFT_BUDGET_GZIP_BYTES = 500 * 1024; // soft warning only

function walk(dir) {
  const out = [];
  for (const entry of readdirSync(dir)) {
    const full = join(dir, entry);
    if (statSync(full).isDirectory()) out.push(...walk(full));
    else out.push(full);
  }
  return out;
}

let files;
try {
  files = walk(dist);
} catch {
  console.error("verify:mvp-bundle — dist/ missing; run `pnpm build` first");
  process.exit(1);
}

let failed = false;

for (const f of files) {
  const name = f.split("/").pop();
  if (/remoteEntry|__federation/.test(name)) {
    console.error(`FAIL: Module Federation artifact found: ${name}`);
    failed = true;
  }
}

const jsEntries = files.filter((f) => f.endsWith(".js") && !f.endsWith(".map"));
// Anything but one file is a regression until lazy chunks are needed.
if (jsEntries.length !== 1) {
  console.error(`FAIL: expected exactly one JS bundle, found ${jsEntries.length}`);
  failed = true;
}

let gzipTotal = 0;
for (const f of files.filter((f) => /\.(js|css|html)$/.test(f))) {
  gzipTotal += gzipSync(readFileSync(f)).length;
}
if (gzipTotal > SOFT_BUDGET_GZIP_BYTES) {
  console.warn(
    `WARN: gzip total ${(gzipTotal / 1024).toFixed(0)} KB exceeds soft budget ` +
      `${SOFT_BUDGET_GZIP_BYTES / 1024} KB — cold start at risk`,
  );
}

if (failed) process.exit(1);
console.log(
  `verify:mvp-bundle ok — single bundle, ${jsEntries.length} js file(s), gzip total ${(gzipTotal / 1024).toFixed(0)} KB`,
);
