#!/usr/bin/env bash
# Adds Mathlib, the big library of known math, for proofs that import it.
# Needs lean/install.sh first, and network access to cache.mathlib.org.
set -euo pipefail
export PATH=/opt/lean/current/bin:$PATH
TAG=$(sed 's/.*://' "$(dirname "$0")/lean-toolchain") # Mathlib's versions have the same names as Lean's
DIR=/opt/lean/mathlib
COMMIT=58f6e1abecd1dd1ec62c854c5c1d0aa266502bcf

if [ ! -d "$DIR" ]; then
  git -c advice.detachedHead=false clone -q --depth 1 --branch "$TAG" \
    https://github.com/leanprover-community/mathlib4 "$DIR.part"
  mv "$DIR.part" "$DIR"
fi
[ "$(git -C "$DIR" rev-parse HEAD)" = "$COMMIT" ] || { echo "Unexpected Mathlib version in $DIR" >&2; exit 1; }

cd "$DIR"
# Prebuilt files. We trust the Mathlib team's server for these.
MATHLIB_CACHE_DIR=/opt/lean/mathlib-cache lake exe cache get
rm -rf /opt/lean/mathlib-cache
lake build --no-build Mathlib
# The checker's powerless user may read these files, but never change them.
chmod -R a+rX,go-w "$DIR"
