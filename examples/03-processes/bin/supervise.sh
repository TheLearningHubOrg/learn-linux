#!/usr/bin/env bash
# Solution to README 3.13: restart a command with exponential backoff and
# forward SIGTERM to it.
#
# Usage: supervise.sh [-r max_restarts] [-b base_delay_seconds] -- command [args...]
set -uo pipefail

max_restarts=3
base_delay=1

usage() { echo "usage: $0 [-r max_restarts] [-b base_delay] -- command [args...]" >&2; exit 2; }

while getopts ':r:b:' opt; do
  case "$opt" in
    r) max_restarts="$OPTARG" ;;
    b) base_delay="$OPTARG" ;;
    *) usage ;;
  esac
done
shift $((OPTIND - 1))
(( $# > 0 )) || usage

log() { printf 'supervise: %s\n' "$*"; }

child=""
stopping=0
on_term() {
  stopping=1
  if [[ -n "$child" ]]; then
    kill -TERM "$child" 2>/dev/null || true
  fi
}
trap on_term TERM INT

restarts=0
delay="$base_delay"
while true; do
  "$@" &
  child=$!
  log "started pid $child"

  status=0
  wait "$child" || status=$?
  if (( stopping )); then
    # The first wait was interrupted by the trap (status 128+15); wait again
    # for the child's real exit status.
    status=0
    wait "$child" || status=$?
    log "pid $child exited with status $status during shutdown"
    exit 0
  fi
  log "pid $child exited with status $status"
  child=""

  if (( status == 0 )); then
    exit 0
  fi
  if (( restarts >= max_restarts )); then
    log "giving up after $restarts restarts"
    exit 1
  fi
  restarts=$((restarts + 1))
  log "restarting in $delay s"
  sleep "$delay" &
  wait $! || true
  if (( stopping )); then
    exit 0
  fi
  delay="$(awk -v d="$delay" 'BEGIN { print d * 2 }')"
done
