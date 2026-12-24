#!/usr/bin/env bash
# Copyright (C) 2026 Suleimanov Roman Muzafeddinovich and contributors
# SPDX-License-Identifier: LicenseRef-Prosperity-3.0.0
#
# Committed documentation and code are English-only (AGENTS.md rule 1).
# Russian is local-only by design (gitignored RU drafts in the repo root
# and docs/SETUP_LOG.md are not tracked, so git ls-files never sees them).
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
  echo "Committed docs are English-only (AGENTS.md rule 1)." >&2
  echo "Move RU content to a local-only file or translate it." >&2
  exit 1
fi
