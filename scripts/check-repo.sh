#!/usr/bin/env bash
# Copyright 2026 The osvbng Authors
# SPDX-License-Identifier: GPL-2.0-or-later

# What CI can check without building FRR: every file of ours carries
# the GPL-2.0-or-later header, every patch carries its header block,
# and nothing carries the characters the style rule bans.

set -euo pipefail
cd "$(dirname "$0")/.."

fail=0
while IFS= read -r f; do
  head -5 "$f" | grep -q 'SPDX-License-Identifier: GPL-2.0-or-later' || {
    echo "$f: missing GPL-2.0-or-later SPDX header"; fail=1; }
done < <(git ls-files '*.sh' 'Makefile' 'Dockerfile*' '*/Dockerfile*' '*.yml' '*.yaml' 'build/config.site')

# The patch header block (README.md): what breaks without it, where it
# stands upstream.
for p in patches/*.patch; do
  [ -e "$p" ] || continue
  for field in Problem Upstream Upstream-Status; do
    awk '/^diff --git/{exit} {print}' "$p" | grep -q "^$field: " || {
      echo "$p: header has no $field: line"; fail=1; }
  done
done

if grep -rn -P '[\x{2013}\x{2014}\x{2192}\x{2190}\x{2713}\x{2714}]|[\x{1F300}-\x{1FAFF}]' --include='*.md' --include='*.sh' --include='*.yml' --include='*.patch' --include='Makefile' --include='config.site' . 2>/dev/null | grep -v '^./LICENSE'; then
  echo "banned characters above (em dash, en dash, arrows, emoji)"
  fail=1
fi
exit $fail
