#!/usr/bin/env bash
# Compare how every diagram renders at a base git ref and in the working tree.
#
#   tests/visual-diff.sh [base-ref]                     # default: main
#   tests/visual-diff.sh main docs/snippets/recipes    # only this directory
#
# Renders all test suites, docs snippets and examples to PNG on both sides and
# compares them pixel by pixel (ImageMagick). Lists added, removed, changed and
# broken files, and writes old/new/diff images to $OUT (default: a temp dir).
# Exits 1 if anything changed or failed to compile.
#
# Env: OUT=<dir> output directory, PPI=<n> resolution (100), JOBS=<n> parallelism.
# Reusing the same OUT skips re-rendering a base commit that is already there.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BASE="${1:-main}"
ONLY="${2:-}"
OUT="${OUT:-$(mktemp -d)}"
export PPI="${PPI:-100}"
cores="$(nproc)"
JOBS="${JOBS:-$((cores > 3 ? cores - 2 : 1))}"

# render <tree> <relative .typ path> <output dir>
render() {
  local stem="${2%.typ}"
  stem="${stem//\//__}"
  if ! typst compile --root "$1" --ppi "$PPI" "$1/$2" "$3/$stem-{p}.png" 2>"$3/$stem.err"; then
    echo "$2" >>"$3/FAILED"
  else
    rm -f "$3/$stem.err"
  fi
}
export -f render

render_tree() { # <tree> <output dir> [only this directory]
  (cd "$1" && find ${3:-tests docs/snippets examples} -name '*.typ' ! -path 'tests/harness.typ' ! -path '*/out/*' | sort) |
    xargs -P "$JOBS" -I{} bash -c 'render "$@"' _ "$1" {} "$2"
}

key="$(git -C "$ROOT" rev-parse "$BASE^{commit}") $PPI"
if [ "$(cat "$OUT/base.key" 2>/dev/null)" != "$key" ]; then
  rm -rf "$OUT/src" "$OUT/old" "$OUT/base.key"
  mkdir -p "$OUT/src" "$OUT/old"
  git -C "$ROOT" archive "$BASE" src tests docs/snippets examples | tar -x -C "$OUT/src"
  render_tree "$OUT/src" "$OUT/old"
  echo "$key" >"$OUT/base.key"
fi
rm -rf "$OUT/new" "$OUT/diff"
mkdir -p "$OUT/new" "$OUT/diff"
render_tree "$ROOT" "$OUT/new" "$ONLY"

# check <png>: one line if it is new or differs from the base render.
check() {
  local name ae
  name="$(basename "$1")"
  if [ ! -f "$OUT/old/$name" ]; then
    echo "ADDED     $name"
  elif ! cmp -s "$OUT/old/$name" "$1"; then
    # AE = differing pixels; `compare` exits 1 on any difference.
    ae="$(compare -metric AE "$OUT/old/$name" "$1" "$OUT/diff/$name" 2>&1 || true)"
    case "$ae" in
      0 | "0 (0)") rm -f "$OUT/diff/$name" ;;
      *) echo "CHANGED   $name ($ae px)" ;;
    esac
  fi
}
export OUT
export -f check

total="$(find "$OUT/new" -name '*.png' | wc -l)"
report="$(
  [ ! -f "$OUT/new/FAILED" ] || sed 's/^/BROKEN    /' "$OUT/new/FAILED"
  find "$OUT/new" -name '*.png' -print0 | xargs -0 -r -P "$JOBS" -I{} bash -c 'check "$1"' _ {}
  for old in "$OUT"/old/${ONLY//\//__}*.png; do
    [ -f "$OUT/new/$(basename "$old")" ] || echo "REMOVED   $(basename "$old")"
  done
)"
changed="$(grep -c . <<<"$report" || true)"
sort <<<"$report"

echo
echo "$total images compared with $BASE, $changed differences. Images: $OUT"
[ "$changed" -eq 0 ]
