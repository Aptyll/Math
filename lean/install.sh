#!/usr/bin/env bash
# Installs the pinned Lean release and the sandbox tool. Safe to run twice.
# Linux x86_64, Debian/Ubuntu, run as root (the usual cloud agent setup).
set -euo pipefail
VERSION=$(sed 's/.*:v//' "$(dirname "$0")/lean-toolchain") # change it there, then the line below
# Recorded from our first download on 2026-12-23. It catches later changes to
# the file, but it is not an independent signature from the Lean team.
SHA256=dd354d8f12414de3ca9c53290c70c38f4272bd6d6c9b659da24fd3438873bea1
ROOT=/opt/lean
NAME=lean-$VERSION-linux

if ! command -v zstd >/dev/null || ! command -v bwrap >/dev/null; then
  apt-get update -q
  apt-get install -y -q zstd bubblewrap
fi

if [ ! -x "$ROOT/$NAME/bin/lake" ]; then
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  curl -fsSL -o "$tmp/lean.tar.zst" \
    "https://github.com/leanprover/lean4/releases/download/v$VERSION/$NAME.tar.zst"
  echo "$SHA256  $tmp/lean.tar.zst" | sha256sum -c -
  mkdir -p "$ROOT" "$tmp/out"
  tar --zstd -xf "$tmp/lean.tar.zst" -C "$tmp/out"
  mv "$tmp/out/$NAME" "$ROOT/$NAME"
fi
ln -sfn "$NAME" "$ROOT/current"

# The checker must not run as root, so it gets its own powerless user.
id leancheck >/dev/null 2>&1 || useradd --system --no-create-home --shell /usr/sbin/nologin leancheck

"$ROOT/current/bin/lean" --version
