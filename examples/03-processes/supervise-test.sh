#!/usr/bin/env bash
# Tests for the README 3.13 solution in bin/supervise.sh.
set -euo pipefail
source "$(dirname "$0")/../lib/assert.sh"

sup="$(cd "$(dirname "$0")" && pwd)/bin/supervise.sh"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
cd "$work"

# A command that always fails: three restarts with doubling delays, then give up.
status=0
out="$(bash "$sup" -r 3 -b 0.1 -- bash -c 'exit 1')" || status=$?
assert_eq "1" "$status" "gives up with status 1"
assert_eq "restarting in 0.1 s,restarting in 0.2 s,restarting in 0.4 s" \
  "$(grep -o 'restarting in .* s' <<< "$out" | paste -sd, -)" "backoff doubles each time"
assert_match 'giving up after 3 restarts' "$out" "logs that it gave up"

# A command that fails once and then succeeds: one restart, final status 0.
status=0
out="$(bash "$sup" -r 3 -b 0.1 -- bash -c '[[ -e flag ]] || { touch flag; exit 1; }; exit 0')" || status=$?
assert_eq "0" "$status" "succeeds after one restart"
assert_eq "1" "$(grep -c 'restarting in' <<< "$out")" "restarted exactly once"

# SIGTERM to the supervisor is forwarded to the child, and the supervisor exits 0.
bash "$sup" -- sleep 30 > sup.log &
pid=$!
for _ in $(seq 50); do grep -q 'started pid' sup.log && break; sleep 0.1; done
kill -TERM "$pid"
status=0
wait "$pid" || status=$?
assert_eq "0" "$status" "supervisor exits 0 on SIGTERM"
assert_match 'exited with status 143 during shutdown' "$(cat sup.log)" "child got SIGTERM (143)"

# No command is a usage error.
assert_status 2 "missing command exits 2" bash "$sup" -r 1

finish
