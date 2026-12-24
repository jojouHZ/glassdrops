#!/usr/bin/env bash
# Copyright (C) 2026 Suleimanov Roman Muzafeddinovich and contributors
# SPDX-License-Identifier: LicenseRef-Prosperity-3.0.0
#
# Zero-persistence guard — the product's hard invariant as code.
# GlassDrops must NEVER gain a disk-persistence dependency: no SQL drivers,
# no ORMs, no Redis, no embedded databases. RAM-only, TTL, zero-trace.
# If this check fails, the architecture has been broken — do not weaken it,
# escalate to the owner.
set -uo pipefail
cd "$(dirname "$0")/.."

# bbolt is the sanctioned exception: the founding specs (anti-abuse.md,
# monetization.md) use it for anonymous hashed stats (waitlist votes,
# abuse strikes) — never for user payloads, files or initData.
banned='pgx|go-redis|redis-client|sqlite|sqlx|gorm|buntdb|badger|leveldb|pebble|mysql|lib/pq|mongo-driver'
failed=0

if grep -qE "(${banned})" go.mod go.sum 2>/dev/null; then
  echo "FAIL: disk-persistence dependency in Go module:" >&2
  grep -nE "(${banned})" go.mod go.sum 2>/dev/null | head -5 >&2
  failed=1
fi

# pnpm-lock integrity hashes can contain the substring 'redis' — match only
# real package specifiers (start of a key or a slash-name), not hashes.
if grep -E "^[[:space:]]*(/?(@[a-z0-9-]+/)?(pgx|redis|ioredis|sqlite3?|better-sqlite3|typeorm|prisma|mongoose|sequelize|knex|mysql2?|pg))(@|:)" pnpm-lock.yaml 2>/dev/null | head -5; then
  echo "FAIL: disk-persistence dependency in pnpm-lock.yaml (see above)" >&2
  failed=1
fi

if [ "$failed" -eq 0 ]; then
  echo "zero-persistence guard ok — no disk database dependencies"
else
  echo "" >&2
  echo "GlassDrops is RAM-only by design (AGENTS.md invariant 8)." >&2
  echo "Remove the dependency or get an explicit owner decision." >&2
  exit 1
fi
