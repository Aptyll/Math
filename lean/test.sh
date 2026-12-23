#!/usr/bin/env bash
# Tests the checker itself: it must accept the good example and reject every
# bad one for the reason we planted, not because of some unrelated failure.
set -euo pipefail
cd "$(dirname "$0")"
logs=$(mktemp -d)
trap 'rm -rf "$logs"' EXIT

# folder | expected exit code | text the output must contain
cases='good_proof|0|Lean default kernel accepts the solution
bad_wrong_proof|1|Tactic `rfl` failed
bad_sorry|1|Illegal axiom detected: '\''sorryAx'\''
bad_extra_axiom|1|Illegal axiom detected: '\''wishful_thinking'\''
bad_changed_statement|1|theorem statement do not match
bad_changed_definition|1|Const does not match between challenge and target '\''Special'\''
bad_skip_kernel|1|Lean default kernel rejected the solution'
if [ -d /opt/lean/mathlib/.lake/build ]; then
  cases+='
good_mathlib_proof|0|Lean default kernel accepts the solution
bad_mathlib_sorry|1|Illegal axiom detected: '\''sorryAx'\'''
else
  echo "skip  the two Mathlib examples (run lean/install-mathlib.sh to include them)"
fi

while IFS='|' read -r name _ _; do
  { code=0; ./check.sh "examples/$name" >"$logs/$name" 2>&1 || code=$?; echo "$code" >"$logs/$name.code"; } &
done <<<"$cases"
wait

failed=0
while IFS='|' read -r name want text; do
  got=$(cat "$logs/$name.code")
  if [ "$got" = "$want" ] && grep -qF -- "$text" "$logs/$name"; then
    echo "ok    $name"
  else
    echo "FAIL  $name (exit $got, wanted $want and: $text)"
    sed 's/^/      /' "$logs/$name"
    failed=1
  fi
done <<<"$cases"
exit $failed
