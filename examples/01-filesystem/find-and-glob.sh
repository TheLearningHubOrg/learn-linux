#!/usr/bin/env bash
# README 1.8: globbing versus find, and safe handling of awkward file names.
set -euo pipefail
source "$(dirname "$0")/../lib/assert.sh"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
cd "$work"

mkdir -p logs/app logs/nginx
touch -d '10 days ago' logs/app/old.log
touch logs/app/new.log logs/nginx/access.log
touch "logs/app/name with spaces.log"
printf '%2048s' '' > logs/nginx/big.log   # 2 KiB of spaces

# A glob is expanded by the shell, in the current directory only, sorted.
cd logs/app
files=(*.log)
assert_eq "3" "${#files[@]}" "*.log matches three files in logs/app"
cd "$work"

# With no match, bash passes the pattern through literally unless nullglob is set.
none=(*.nomatch)
assert_eq "*.nomatch" "${none[0]}" "unmatched glob stays literal by default"
shopt -s nullglob
none=(*.nomatch)
assert_eq "0" "${#none[@]}" "nullglob turns an unmatched glob into nothing"
shopt -u nullglob

# globstar adds ** for recursion inside bash.
shopt -s globstar
deep=(logs/**/*.log)
assert_eq "5" "${#deep[@]}" "** finds logs in every subdirectory"
shopt -u globstar

# find walks the tree itself and filters on metadata.
assert_eq "5" "$(find logs -type f -name '*.log' | wc -l | tr -d ' ')" "find -name counts all logs"
assert_eq "logs/app/old.log" "$(find logs -name '*.log' -mtime +7)" "find -mtime +7 picks files older than a week"
assert_eq "logs/nginx/big.log" "$(find logs -type f -size +1k)" "find -size +1k picks the big file"
assert_eq "logs/app logs/nginx" "$(find logs -mindepth 1 -type d | sort | tr '\n' ' ' | sed 's/ $//')" "find -type d lists directories"

# -print0 with xargs -0 survives spaces and newlines in names.
find logs -name '*spaces*' -print0 | xargs -0 rm --
assert_status 1 "file with spaces was removed via -print0 | xargs -0" test -e "logs/app/name with spaces.log"

# -exec ... {} + batches arguments like xargs, without a pipe.
count="$(find logs -name '*.log' -exec ls -1 {} + | wc -l | tr -d ' ')"
assert_eq "4" "$count" "find -exec {} + runs ls once over all matches"

# Quoting matters: an unquoted variable is split on spaces.
name="report final.txt"
touch "$name"
# shellcheck disable=SC2086  # deliberately unquoted to show word splitting
set -- $name
assert_eq "2" "$#" "unquoted \$name splits into two words"
set -- "$name"
assert_eq "1" "$#" "quoted \"\$name\" stays one word"

finish
