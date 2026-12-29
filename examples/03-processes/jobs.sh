#!/usr/bin/env bash
# README 3.5 and 3.9: background jobs, collecting statuses, and bounded parallelism.
set -euo pipefail
source "$(dirname "$0")/../lib/assert.sh"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
cd "$work"

# Start three jobs, then wait for each PID to get its own exit status.
bash -c 'sleep 0.2; exit 0' & a=$!
bash -c 'sleep 0.1; exit 4' & b=$!
bash -c 'sleep 0.3; exit 0' & c=$!
statuses=()
for p in "$a" "$b" "$c"; do
  s=0
  wait "$p" || s=$?
  statuses+=("$s")
done
assert_eq "0 4 0" "${statuses[*]}" "wait PID returns each job's status"

# A bare `wait` returns 0 even if a job failed: it does not report failures.
bash -c 'exit 5' &
bash -c 'exit 0' &
assert_status 0 "plain wait ignores job failures" wait

# wait -n returns as soon as any job finishes (bash 4.3+).
bash -c 'sleep 1' & slow=$!
bash -c 'sleep 0.1; exit 7' & fast=$!
s=0
wait -n "$slow" "$fast" || s=$?
assert_eq "7" "$s" "wait -n reports the first job to finish"
kill "$slow" 2>/dev/null || true
wait "$slow" 2>/dev/null || true

# Bounded parallelism: never more than MAX jobs at once.
MAX=2
running_max=0
: > log
for i in 1 2 3 4 5 6; do
  while (( $(jobs -rp | wc -l) >= MAX )); do
    wait -n || true
  done
  bash -c "echo start-$i >> log; sleep 0.2; echo end-$i >> log" &
  now=$(jobs -rp | wc -l)
  if (( now > running_max )); then running_max=$now; fi
done
wait
assert_eq "6" "$(grep -c '^end-' log)" "all six tasks finished"
if (( running_max <= MAX )); then
  assert_eq "ok" "ok" "never more than $MAX jobs ran at once"
else
  assert_eq "<= $MAX" "$running_max" "never more than $MAX jobs ran at once"
fi

# xargs -P does the same fan-out without shell bookkeeping.
printf '%s\n' 1 2 3 4 | xargs -P 2 -I{} sh -c 'echo done-{} >> xlog'
assert_eq "4" "$(wc -l < xlog | tr -d ' ')" "xargs -P 2 ran all four"

# nohup makes the child ignore SIGHUP, so a closed terminal does not kill it.
nohup bash -c 'sleep 0.6; echo survived > nohup.out.txt' > /dev/null 2>&1 &
p=$!
sleep 0.2   # let nohup exec and set SIGHUP to ignored
kill -HUP "$p"
s=0
wait "$p" || s=$?
assert_eq "0" "$s" "nohup'd job ignored SIGHUP and exited 0"
assert_eq "survived" "$(cat nohup.out.txt)" "nohup'd job finished its work"

finish
