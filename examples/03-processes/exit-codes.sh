#!/usr/bin/env bash
# README 3.7: exit statuses, 128+N for signals, and pipeline status.
set -euo pipefail
source "$(dirname "$0")/../lib/assert.sh"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
cd "$work"

assert_status 0 "true exits 0" true
assert_status 1 "false exits 1" false
assert_status 3 "exit 3 is passed through" bash -c 'exit 3'
assert_status 127 "unknown command is 127" bash -c 'no-such-command-xyz'
assert_status 2 "grep uses 2 for errors, 1 for no match" grep -q x /no/such/file
assert_status 1 "grep with no match is 1" grep -q needle /dev/null

# Exit statuses are 8 bits wide: 256 wraps to 0, 300 to 44.
assert_status 0 "exit 256 wraps to 0" bash -c 'exit 256'
assert_status 44 "exit 300 wraps to 44" bash -c 'exit 300'

# A process killed by signal N is reported by the shell as 128 + N.
status=0
sleep 30 &
pid=$!
kill -TERM "$pid"
wait "$pid" || status=$?
assert_eq "143" "$status" "SIGTERM (15) gives 143"
assert_eq "TERM" "$(kill -l "$status")" "kill -l 143 names the signal"

status=0
sleep 30 &
pid=$!
kill -KILL "$pid"
wait "$pid" || status=$?
assert_eq "137" "$status" "SIGKILL (9) gives 137, the usual OOM-kill code"

# timeout(1) reports 124 when it had to stop the command.
assert_status 124 "timeout returns 124 on expiry" timeout 0.2 sleep 5
assert_status 137 "timeout --preserve-status -s KILL returns 128+9" timeout --preserve-status -s KILL 0.2 sleep 5

# Pipelines: by default the status is the last command's.
set +o pipefail
false | true
assert_eq "0" "$?" "without pipefail, false | true is 0"
false | true
assert_eq "1 0" "${PIPESTATUS[*]}" "PIPESTATUS keeps every stage's status"
set -o pipefail
status=0
false | true || status=$?
assert_eq "1" "$status" "with pipefail the failure is reported"

# `cmd || true` is the explicit way to allow a failure under set -e.
assert_status 0 "|| true swallows a failure on purpose" bash -c 'set -e; false || true; exit 0'
assert_status 1 "set -e stops at the first failure" bash -c 'set -e; false; exit 0'

finish
