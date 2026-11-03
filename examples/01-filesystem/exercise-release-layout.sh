#!/usr/bin/env bash
# Solution to README 1.12: a release layout with a relative "current" symlink
# and a hard-linked log file.
set -euo pipefail
source "$(dirname "$0")/../lib/assert.sh"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
cd "$work"

# One mkdir with brace expansion builds the whole tree.
mkdir -p lab/{releases/{2026-11-01,2026-11-03},shared/logs}
assert_eq "lab lab/releases lab/releases/2026-11-01 lab/releases/2026-11-03 lab/shared lab/shared/logs" \
  "$(find lab -type d | sort | tr '\n' ' ' | sed 's/ $//')" "brace expansion created every directory"

# 1. Relative symlink: resolved from lab/, so it survives moving lab.
ln -s releases/2026-11-03 lab/current
assert_eq "releases/2026-11-03" "$(readlink lab/current)" "current points at the newest release"

# 2. Hard link: two names, one inode, link count 2.
echo "deployed 2026-11-03" > lab/shared/logs/app.log
ln lab/shared/logs/app.log lab/releases/2026-11-03/app.log
a="$(stat -c '%i %h' lab/shared/logs/app.log)"
b="$(stat -c '%i %h' lab/releases/2026-11-03/app.log)"
assert_eq "$a" "$b" "both names report the same inode and link count"
assert_match ' 2$' "$a" "link count is 2"

# 3. Empty directories.
assert_eq "lab/releases/2026-11-01" "$(find lab -type d -empty)" "only the old release is empty"

# 4. Move the whole tree; the relative link still resolves.
mkdir moved
mv lab moved/
assert_eq "deployed 2026-11-03" "$(cat moved/lab/current/app.log)" "link works after moving lab"

finish
