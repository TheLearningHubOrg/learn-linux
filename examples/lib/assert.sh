#!/usr/bin/env bash
# Tiny assertion helpers shared by every example script.
# Usage: source "$(dirname "$0")/../lib/assert.sh"
# shellcheck disable=SC2034  # PASS/FAIL are read by finish()

# Byte-order sorting and messages, so output matches on every machine.
export LC_ALL=C

PASS=0
FAIL=0
SKIP=0

assert_eq() {
  local expected="$1" actual="$2" label="$3"
  if [[ "$expected" == "$actual" ]]; then
    PASS=$((PASS + 1))
    printf '  ok   %s\n' "$label"
  else
    FAIL=$((FAIL + 1))
    printf '  FAIL %s\n       expected: %q\n       actual:   %q\n' "$label" "$expected" "$actual"
  fi
}

assert_match() {
  local pattern="$1" actual="$2" label="$3"
  if [[ "$actual" =~ $pattern ]]; then
    PASS=$((PASS + 1))
    printf '  ok   %s\n' "$label"
  else
    FAIL=$((FAIL + 1))
    printf '  FAIL %s\n       /%s/ did not match %q\n' "$label" "$pattern" "$actual"
  fi
}

# assert_status <expected-exit-code> <label> <command> [args...]
# Runs the command with its output discarded and compares its exit status.
assert_status() {
  local expected="$1" label="$2"
  shift 2
  local actual=0
  "$@" >/dev/null 2>&1 || actual=$?
  assert_eq "$expected" "$actual" "$label"
}

skip() {
  SKIP=$((SKIP + 1))
  printf '  skip %s\n' "$1"
}

# is_root: permission checks are bypassed for UID 0, so some examples skip.
is_root() {
  [[ "$(id -u)" -eq 0 ]]
}

# wait_for_file <path> [tries]: poll every 0.1 s until a file exists.
wait_for_file() {
  local path="$1" tries="${2:-50}"
  while (( tries-- > 0 )); do
    [[ -e "$path" ]] && return 0
    sleep 0.1
  done
  return 1
}

finish() {
  printf '  %d passed, %d failed, %d skipped\n' "$PASS" "$FAIL" "$SKIP"
  [[ "$FAIL" -eq 0 ]]
}
