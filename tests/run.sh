#!/usr/bin/env bash
# Compile every `tests/*/test.typ` to SVG under `tests/*/out/`.
#
#   ./tests/run.sh             # all suites
#   ./tests/run.sh bus wire    # only these suites
#
# Exits non-zero if any suite fails to compile (or names no test file).
set -u

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
command -v typst >/dev/null || { echo "error: typst CLI not found" >&2; exit 1; }

if [ $# -gt 0 ]; then
  suites=("$@")
else
  suites=()
  for t in "$ROOT"/tests/*/test.typ; do suites+=("$(basename "$(dirname "$t")")"); done
fi

# compile <suite>: typst writes one SVG per page; `{n}` expands to the page number.
compile() {
  local out="$ROOT/tests/$1/out" err
  if [ ! -f "$ROOT/tests/$1/test.typ" ]; then
    echo "FAIL  $1 (no such suite)"
    return
  fi
  mkdir -p "$out"
  if err="$(typst compile --root "$ROOT" "$ROOT/tests/$1/test.typ" "$out/test-{n}.svg" 2>&1)"; then
    echo "PASS  $1"
  else
    printf 'FAIL  %s\n%s\n' "$1" "$(sed 's/^/      /' <<<"$err")"
  fi
}
export ROOT
export -f compile

cores="$(nproc)"
log="$(printf '%s\0' "${suites[@]}" |
  xargs -0 -P "${JOBS:-$((cores > 3 ? cores - 2 : 1))}" -I{} bash -c 'compile "$1"' _ {})"
echo "$log"

pass="$(grep -c '^PASS ' <<<"$log")"
fail="$(grep -c '^FAIL ' <<<"$log")"
echo
echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ] && [ "$pass" -eq "${#suites[@]}" ]
