#!/usr/bin/env bash
# Copyright (C) 2026 Suleimanov Roman Muzafeddinovich and contributors
# SPDX-License-Identifier: LicenseRef-Prosperity-3.0.0
#
# Negative probes: the zero-persistence guard must reject these dependencies
# and must not reject lockfile noise.
set -uo pipefail
cd "$(dirname "$0")/.."

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/scripts"
cp scripts/check-zero-persistence.sh "$tmp/scripts/"
failed=0

probe() { # probe <reject|accept> <go.mod line> <pnpm-lock line>
  printf '%s\n' "$2" >"$tmp/go.mod"
  printf '%s\n' "$3" >"$tmp/pnpm-lock.yaml"
  local got=accept
  bash "$tmp/scripts/check-zero-persistence.sh" >/dev/null 2>&1 || got=reject
  [ "$got" = "$1" ] || { echo "expected $1: '$2' '$3'" >&2; failed=1; }
}

for m in github.com/jackc/pgx/v5 modernc.org/sqlite modernc.org/ql go.etcd.io/bbolt \
  github.com/boltdb/bolt github.com/nutsdb/nutsdb github.com/redis/go-redis/v9; do
  probe reject "require $m v1.0.0" ""
done
for p in "  pg@8.0.0:" "  '@prisma/client@6.0.0':" "  level@9.0.0:" "  lmdb@3.0.0:" \
  "  dexie@4.0.0:" "      better-sqlite3: 11.0.0"; do
  probe reject "module x" "$p"
done
probe accept "module x" "    resolution: {integrity: sha512-abc/pg+redis/level==}"
probe accept "module x" "  '@vue/shared@3.5.0':"

[ "$failed" -eq 0 ] && echo "policy check probes ok"
exit "$failed"
