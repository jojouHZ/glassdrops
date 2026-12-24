#!/usr/bin/env bash
# Copyright (C) 2026 GlassDrops contributors
# SPDX-License-Identifier: AGPL-3.0-only
#
# Every committed source file must carry the AGPLv3 header
# (AGENTS.md rule 4). Generated files (lockfiles, dist) are excluded.
set -uo pipefail
cd "$(dirname "$0")/.."

missing=0
while IFS= read -r f; do
  head -5 "$f" | grep -q "SPDX-License-Identifier: AGPL-3.0-only" && continue
  # .vue files put the header in an HTML comment before <script> — check a bit deeper
  case "$f" in
    *.vue) head -8 "$f" | grep -q "SPDX-License-Identifier: AGPL-3.0-only" && continue ;;
  esac
  echo "missing AGPL header: $f" >&2
  missing=1
done < <(git ls-files '*.go' '*.ts' '*.vue' '*.mjs' | grep -v -E '\.test\.ts$|spec\.ts$' ; git ls-files '*.test.ts' '*.spec.ts')

if [ "$missing" -eq 0 ]; then
  echo "license headers ok"
else
  exit 1
fi
