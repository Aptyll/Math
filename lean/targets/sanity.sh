#!/usr/bin/env bash
# Usage: lean/targets/sanity.sh
# Proves the small sanity checks about each target's definitions. This does not use
# the full checker in lean/check.sh, because we wrote these proofs ourselves and they
# are only a test of the wording.
set -euo pipefail
LEAN_BIN=${LEAN_BIN:-/opt/lean/current/bin}
here=$(cd "$(dirname "$0")" && pwd)
cd /opt/lean/mathlib || { echo "Run lean/install.sh and lean/install-mathlib.sh first." >&2; exit 2; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
status=0
for dir in "$here"/*/; do
  name=$(basename "$dir")
  # Everything before the first `theorem ... := by sorry` target, then the checks.
  first=$(head -1 "$dir/theorems.txt" | sed 's/^YangMills\.//')
  { sed "/^theorem $first /,\$d" "$dir/Challenge.lean"; cat "$dir/Sanity.lean"; } > "$tmp/$name.lean"
  if out=$(PATH="$LEAN_BIN:$PATH" lake env lean "$tmp/$name.lean" 2>&1) &&
     ! grep -q 'sorryAx\|declaration uses' <<<"$out" &&
     [ "$(grep -o 'depends on axioms: \[[^]]*\]' <<<"$out" | tr -d '[]' | sed 's/.*: //' | tr ',' '\n' | tr -d ' ' | sort -u | grep -vcE '^(propext|Classical.choice|Quot.sound)$')" = 0 ]; then
    echo "SANITY OK: $name ($(grep -c '^theorem' "$dir/Sanity.lean") facts)"
  else
    echo "SANITY FAILED: $name"; echo "$out"; status=1
  fi
done
exit $status
