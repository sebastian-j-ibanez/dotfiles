#! /usr/bin/bash
set -euo pipefail

# Rebuilds Helix 25.07.1's pinned tree-sitter-haskell grammar with
# -fno-strict-aliasing to avoid a GCC 16 heap corruption crash.
# See docs/helix-haskell-crash.md for details.

HELIX_AFFECTED_VERSION="25.07.1"
GRAMMAR_REPO="https://github.com/tree-sitter/tree-sitter-haskell"
GRAMMAR_REV="0975ef72fc3c47b530309ca93937d7d143523628"

force=false
if [[ "${1:-}" == "--force" ]]; then
  force=true
fi

if command -v helix >/dev/null 2>&1; then
  helix_version="$(helix --version | awk '{print $2}')"
  if [[ "$helix_version" != "$HELIX_AFFECTED_VERSION" && "$force" != true ]]; then
    echo "      Skipping: Helix $helix_version detected (fix targets $HELIX_AFFECTED_VERSION)."
    echo "      Re-run with --force to build anyway."
    exit 0
  fi
fi

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
out_dir="$script_dir/../helix/.config/helix/runtime/grammars"
out_file="$out_dir/haskell.so"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

echo "      Building fixed tree-sitter-haskell grammar..."
git clone --quiet "$GRAMMAR_REPO" "$tmp"
git -C "$tmp" checkout --quiet "$GRAMMAR_REV"

mkdir -p "$out_dir"
gcc -shared -fPIC -O2 -fno-strict-aliasing \
  -I "$tmp/src" \
  "$tmp/src/parser.c" "$tmp/src/scanner.c" \
  -o "$out_file"

echo "      Built $out_file"
