#!/usr/bin/env bash
# Copyright (C) 2026 Suleimanov Roman Muzafeddinovich and contributors
# SPDX-License-Identifier: LicenseRef-Prosperity-3.0.0
#
# Committed documentation and code are English-only.
set -uo pipefail
cd "$(dirname "$0")/.."

found=0
while IFS= read -r f; do
  if grep -qP '[\x{0400}-\x{04FF}]' "$f" 2>/dev/null; then
    echo "cyrillic in committed file: $f" >&2
    found=1
  fi
done < <(git ls-files '*.md' '*.go' '*.ts' '*.vue' '*.yml' '*.yaml' '*.json' '*.mjs' '*.html' | grep -v pnpm-lock.yaml)

if [ "$found" -eq 0 ]; then
  echo "no-cyrillic check ok"
else
  echo "" >&2
  echo "Committed docs are English-only." >&2
  echo "Translate the content." >&2
  exit 1
fi
