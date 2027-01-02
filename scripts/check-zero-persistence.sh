#!/usr/bin/env bash
# Copyright (C) 2026 Suleimanov Roman Muzafeddinovich and contributors
# SPDX-License-Identifier: LicenseRef-Prosperity-3.0.0
#
# No-persistence guard: the server stores nothing, so database and on-disk
# store dependencies are rejected.
set -uo pipefail
cd "$(dirname "$0")/.."

banned='pgx|go-redis|redis-client|sqlite|sqlx|gorm|buntdb|badger|bbolt|boltdb|nutsdb|modernc\.org/ql|lmdb|leveldb|pebble|mysql|lib/pq|mongo-driver'
failed=0

if grep -qE "(${banned})" go.mod go.sum 2>/dev/null; then
  echo "FAIL: disk-persistence dependency in Go module:" >&2
  grep -nE "(${banned})" go.mod go.sum 2>/dev/null | head -5 >&2
  failed=1
fi

# pnpm-lock integrity hashes can contain the substring 'redis' — match only
# real package specifiers (start of a key or a slash-name), not hashes.
names='pg|redis|ioredis|sqlite3?|better-sqlite3|typeorm|prisma|@prisma/client|mongoose|sequelize|knex|mysql2?|level|lmdb|dexie|idb|localforage'
if grep -E "^[[:space:]]*'?/?(${names})(@|'?:)" pnpm-lock.yaml 2>/dev/null | head -5; then
  echo "FAIL: disk-persistence dependency in pnpm-lock.yaml (see above)" >&2
  failed=1
fi

if [ "$failed" -eq 0 ]; then
  echo "zero-persistence guard ok — no disk database dependencies"
else
  echo "" >&2
  echo "Ristrel Drop stores no data by design." >&2
  echo "Remove the dependency or get an explicit owner decision." >&2
  exit 1
fi
