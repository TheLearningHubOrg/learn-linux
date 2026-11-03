#!/usr/bin/env bash
# README 3.6: read process state from /proc, stop and continue a process,
# and create (then clear) a zombie.
set -euo pipefail
source "$(dirname "$0")/../lib/assert.sh"

if [[ ! -r /proc/self/status || "$(uname -s)" != Linux ]]; then
  skip "needs a Linux /proc filesystem"
  finish
  exit 0
fi

work="$(mktemp -d)"
cleanup() {
  [[ -n "${parent:-}" ]] && kill "$parent" 2>/dev/null || true
  [[ -n "${pid:-}" ]] && kill -CONT "$pid" 2>/dev/null && kill "$pid" 2>/dev/null || true
  rm -rf "$work"
}
trap cleanup EXIT
cd "$work"

# state_of PID -> one letter: R running, S sleeping, T stopped, Z zombie, D disk wait
state_of() { awk '/^State:/ { print $2 }' "/proc/$1/status"; }

# $$ is the script's PID; $BASHPID changes inside a subshell.
assert_match '^[0-9]+$' "$$" "\$\$ is a number"
inner="$(echo "$BASHPID")"
if [[ "$inner" != "$$" ]]; then
  assert_eq "differs" "differs" "a subshell has its own \$BASHPID"
else
  assert_eq "differs" "same" "a subshell has its own \$BASHPID"
fi

# PPid of a child is the shell that started it.
sleep 30 &
pid=$!
sleep 0.2   # give the forked child time to exec sleep
assert_eq "$$" "$(awk '/^PPid:/ { print $2 }' "/proc/$pid/status")" "child's PPid is this shell"
assert_eq "S" "$(state_of "$pid")" "a sleeping process is in state S"
assert_eq "sleep" "$(cat "/proc/$pid/comm")" "/proc/PID/comm holds the command name"
assert_eq "sleep 30" "$(tr '\0' ' ' < "/proc/$pid/cmdline" | sed 's/ $//')" "cmdline is NUL-separated argv"

# SIGSTOP freezes it (T), SIGCONT resumes it.
kill -STOP "$pid"
sleep 0.2
assert_eq "T" "$(state_of "$pid")" "SIGSTOP moves it to T (stopped)"
kill -CONT "$pid"
sleep 0.2
assert_eq "S" "$(state_of "$pid")" "SIGCONT returns it to S"
kill "$pid"
wait "$pid" || true
pid=""

# Environment variables are copied into the child at exec time.
APP_MODE=demo sleep 30 &
pid=$!
sleep 0.2
assert_match 'APP_MODE=demo' "$(tr '\0' '\n' < "/proc/$pid/environ")" "environ shows the child's variables"
kill "$pid"
wait "$pid" || true
pid=""

# A zombie: the child exits, but its parent never calls wait().
# `exec sleep 3` replaces the parent shell with a program that never reaps.
bash -c 'sleep 0.2 & echo $! > child.pid; exec sleep 3' &
parent=$!
wait_for_file child.pid
sleep 0.6
child="$(cat child.pid)"
assert_eq "Z" "$(state_of "$child")" "an unreaped child is a zombie (Z)"
assert_status 0 "kill -9 on a zombie 'succeeds' but changes nothing" kill -9 "$child"
assert_eq "Z" "$(state_of "$child")" "still a zombie after kill -9"

# Killing the parent re-parents the zombie to a reaper, which collects it.
kill "$parent"
wait "$parent" || true
parent=""
gone=no
for _ in 1 2 3 4 5 6 7 8 9 10; do
  if [[ ! -e "/proc/$child" ]] || [[ "$(state_of "$child" 2>/dev/null)" != Z ]]; then gone=yes; break; fi
  sleep 0.2
done
if [[ "$gone" == yes ]]; then
  assert_eq "yes" "$gone" "zombie is reaped once its parent dies"
else
  skip "no reaper collected the orphan (PID 1 here does not reap)"
fi

# nice values: field 19 of /proc/PID/stat; nice -n 10 lowers priority.
assert_eq "10" "$(nice -n 10 awk '{ print $19 }' /proc/self/stat)" "nice -n 10 sets niceness 10"

finish
