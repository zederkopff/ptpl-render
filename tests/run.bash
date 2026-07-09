#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
PTPL="$ROOT/bin/ptpl"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

assert_eq() {
  local label=$1 expected=$2 actual=$3
  [[ $actual == "$expected" ]] || fail "$label: expected [$expected], got [$actual]"
}

template="$TMP/prompt.tmpl"
printf 'job=${JOB_NAME} at=$SCHEDULE empty=[${EMPTY}]\n' > "$template"

out=$(JOB_NAME=nightly SCHEDULE='0 3 * * *' EMPTY= "$PTPL" -f "$template")
assert_eq "braced and bare" 'job=nightly at=0 3 * * * empty=[]' "$out"

out=$(JOB_NAME=nightly "$PTPL" -f "$template")
assert_eq "keep unset" 'job=nightly at=$SCHEDULE empty=[${EMPTY}]' "$out"

if JOB_NAME=nightly "$PTPL" -s -f "$template" > "$TMP/out" 2> "$TMP/err"; then
  fail "strict mode should fail"
fi
[[ ! -s $TMP/out ]] || fail "strict mode wrote stdout"
grep -q 'missing variable: SCHEDULE' "$TMP/err" || fail "strict error text"

out=$(printf 'hello ${WHO}\n' | WHO=cron "$PTPL")
assert_eq "stdin" 'hello cron' "$out"

JOB_NAME=nightly SCHEDULE='0 3 * * *' EMPTY= "$PTPL" -f "$template" -o "$TMP/rendered"
assert_eq "output file" 'job=nightly at=0 3 * * * empty=[]' "$(cat "$TMP/rendered")"

printf 'all tests passed\n'
