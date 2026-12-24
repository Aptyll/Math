#!/usr/bin/env bash
# Usage: lean/check-all.sh
# Checks everything here: the checker itself, the wording of our questions, and every
# proof in proofs/. Only accepted proofs belong there, so one rejection fails the lot.
set -uo pipefail
cd "$(dirname "$0")"
failed=0
./test.sh || failed=1
targets/sanity.sh || failed=1
for proof in proofs/*/; do
  [ -d "$proof" ] || continue # none yet
  ./check.sh "$proof" || failed=1
  # A proof named after one of our questions must answer that very question.
  question=targets/$(basename "$proof")
  [ -d "$question" ] || continue
  for file in Challenge.lean theorems.txt; do
    cmp "$question/$file" "$proof$file" || { echo "REJECTED: $proof changes the question"; failed=1; }
  done
done
[ $failed = 0 ] && echo "ALL FINE" || echo "SOMETHING IS WRONG, see above"
exit $failed
