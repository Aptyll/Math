#!/usr/bin/env bash
# Usage: lean/check.sh <folder>
#
# The folder holds:
#   Challenge.lean  what must be proven, with `sorry` as the proof (trusted)
#   Solution.lean   the same statements with real proofs (NOT trusted)
#   theorems.txt    the theorem names to judge, one per line (trusted)
#
# Either Lean file may `import Mathlib`, after lean/install-mathlib.sh has run.
#
# Exit code: 0 accepted, 1 rejected, 2 could not run the check.
set -euo pipefail
LEAN_BIN=${LEAN_BIN:-/opt/lean/current/bin}
MATHLIB=/opt/lean/mathlib

die() { echo "COULD NOT CHECK: $*" >&2; exit 2; }

[ $# -eq 1 ] || die "usage: lean/check.sh <folder>"
[ -x "$LEAN_BIN/lake" ] || die "Lean is not installed. Run lean/install.sh first."
for f in Challenge.lean Solution.lean theorems.txt; do
  [ -f "$1/$f" ] || die "$1/$f is missing"
done
src=$(realpath "$1")

mapfile -t names < <(sed 's/[[:space:]]//g' "$src/theorems.txt" | grep -v '^$' || true)
[ ${#names[@]} -gt 0 ] || die "theorems.txt names no theorems"
json=
for n in "${names[@]}"; do
  case $n in *[\"\\]*) die "bad theorem name: $n" ;; esac
  json+="${json:+, }\"$n\""
done

# Work on a fresh copy, so leftovers from an earlier build cannot fool us.
work=$(mktemp -d /tmp/leancheck.XXXXXX)
trap 'rm -rf "$work"' EXIT
cp "$src/Challenge.lean" "$src/Solution.lean" "$work/"

# The settings files are written here, never taken from the folder, so a solution
# cannot widen the list of allowed axioms.
cat > "$work/lakefile.toml" <<EOF
name = "leancheck"
version = "0.1.0"
[[lean_lib]]
name = "Challenge"
[[lean_lib]]
name = "Solution"
EOF
packages=
if grep -qE '^[[:space:]]*(public |meta )*import .*Mathlib' "$work/Challenge.lean" "$work/Solution.lean"; then
  [ -d "$MATHLIB/.lake/build" ] || die "this needs Mathlib. Run lean/install-mathlib.sh first."
  # Mathlib and the packages it needs, all used read-only from one place.
  for dir in "$MATHLIB" "$MATHLIB"/.lake/packages/*; do
    name=$(basename "$dir")
    config=lakefile.lean
    [ -f "$dir/$config" ] || config=lakefile.toml
    packages+="${packages:+, }{\"type\": \"path\", \"name\": \"$name\", \"dir\": \"$dir\", \"configFile\": \"$config\", \"manifestFile\": \"lake-manifest.json\", \"inherited\": false, \"scope\": \"\"}"
    printf '[[require]]\nname = "%s"\npath = "%s"\n' "$name" "$dir" >> "$work/lakefile.toml"
  done
fi
cat > "$work/comparator.json" <<EOF
{"challenge_module": "Challenge",
 "solution_module": "Solution",
 "theorem_names": [$json],
 "permitted_axioms": ["propext", "Quot.sound", "Classical.choice"]}
EOF
echo "{\"version\": \"1.2.0\", \"packagesDir\": \".lake/packages\", \"packages\": [$packages], \"name\": \"leancheck\", \"lakeDir\": \".lake\"}" \
  > "$work/lake-manifest.json"

run=(env -i "PATH=$LEAN_BIN:/usr/bin:/bin" "HOME=$work" "LANG=C.UTF-8")
if [ "$(id -u)" -eq 0 ]; then
  id leancheck >/dev/null 2>&1 || die "user leancheck is missing. Run lean/install.sh first."
  chown -R leancheck "$work"
  run=(setpriv --reuid=leancheck --regid="$(id -g leancheck)" --clear-groups --no-new-privs "${run[@]}")
fi

# --paranoid also asks the other checkers bundled with Lean to agree.
code=0
(cd "$work" && "${run[@]}" lake comparator --paranoid) || code=$?
case $code in
  0) echo "ACCEPTED: ${names[*]}" ;;
  1) echo "REJECTED: $src" ;;
  *) die "lake comparator exited with code $code" ;;
esac
exit $code
