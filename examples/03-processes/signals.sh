#!/usr/bin/env bash
# README 3.2 and 3.8: graceful shutdown with trap, reload on SIGHUP, and why
# SIGKILL skips cleanup.
set -euo pipefail
source "$(dirname "$0")/../lib/assert.sh"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
cd "$work"

# A long-running worker that handles TERM (stop) and HUP (reload).
cat > worker.sh <<'EOF'
#!/usr/bin/env bash
state="$1"
reloads=0
on_hup()  { reloads=$((reloads + 1)); }
on_term() { echo "clean stop after $reloads reloads" > "$state"; exit 0; }
trap on_hup HUP
trap on_term TERM
touch "$state.ready"
# `sleep & wait` instead of a plain `sleep`: bash runs traps only between
# commands, and `wait` is interrupted by a signal while `sleep` is not.
while true; do
  sleep 1 &
  wait $!
done
EOF
chmod +x worker.sh

./worker.sh "$work/state" &
pid=$!
wait_for_file "$work/state.ready"
assert_status 0 "kill -0 confirms the worker is alive" kill -0 "$pid"

kill -HUP "$pid"
sleep 0.5
kill -HUP "$pid"
sleep 0.5
kill -TERM "$pid"
status=0
wait "$pid" || status=$?
assert_eq "0" "$status" "TERM handler exits 0"
assert_eq "clean stop after 2 reloads" "$(cat "$work/state")" "HUP ran twice, TERM ran cleanup"
assert_status 1 "kill -0 fails once the worker is gone" kill -0 "$pid"

# SIGKILL cannot be trapped: no cleanup runs and the status is 137.
rm -f "$work/state" "$work/state.ready"
./worker.sh "$work/state" &
pid=$!
wait_for_file "$work/state.ready"
kill -KILL "$pid"
status=0
wait "$pid" || status=$?
assert_eq "137" "$status" "SIGKILL gives 137"
assert_status 1 "no state file: the TERM handler never ran" test -e "$work/state"

# The pitfall: with a plain foreground sleep the trap waits for sleep to finish.
cat > slow.sh <<'EOF'
#!/usr/bin/env bash
trap 'exit 0' TERM
touch "$1"
sleep 2
EOF
chmod +x slow.sh
./slow.sh "$work/slow.ready" &
pid=$!
wait_for_file "$work/slow.ready"
start=$SECONDS
kill -TERM "$pid"
wait "$pid" || true
elapsed=$((SECONDS - start))
if (( elapsed >= 1 )); then
  assert_eq "delayed" "delayed" "trap was delayed until the foreground sleep ended"
else
  assert_eq "delayed" "immediate" "trap was delayed until the foreground sleep ended"
fi

# trap -l and kill -l agree on numbers: list a few well-known ones.
assert_eq "HUP" "$(kill -l 1)" "signal 1 is HUP"
assert_eq "KILL" "$(kill -l 9)" "signal 9 is KILL"
assert_eq "TERM" "$(kill -l 15)" "signal 15 is TERM"

finish
