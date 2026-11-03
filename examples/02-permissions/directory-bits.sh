#!/usr/bin/env bash
# README 2.2: what r, w and x mean on a directory.
set -euo pipefail
source "$(dirname "$0")/../lib/assert.sh"

if is_root; then
  skip "root bypasses permission checks; run as a normal user"
  finish
  exit 0
fi
if [[ "$(uname -s)" != Linux ]]; then
  skip "needs Linux file modes"
  finish
  exit 0
fi

work="$(mktemp -d)"
trap 'chmod -R u+rwx "$work"; rm -rf "$work"' EXIT
cd "$work"

mkdir box
echo "secret" > box/file.txt

# r without x: you can read the names, but not reach the inodes behind them.
chmod 400 box
assert_eq "file.txt" "$(ls box 2>/dev/null)" "r-- lists names"
assert_status 1 "r-- cannot open a file inside" cat box/file.txt
assert_status 1 "r-- cannot cd into the directory" cd box

# x without r: you can reach a file if you already know its name.
chmod 100 box
assert_status 2 "--x cannot list the directory" ls box
assert_eq "secret" "$(cat box/file.txt)" "--x can open a known name"

# w needs x too: creating or deleting an entry modifies the directory.
chmod 600 box
assert_status 1 "rw- without x cannot create a file" touch box/new.txt
chmod 300 box
assert_status 0 "-wx can create a file" touch box/new.txt
assert_status 0 "-wx can delete a file" rm box/new.txt

# Deleting a file depends on the directory, not the file's own mode.
chmod 755 box
chmod 444 box/file.txt
assert_status 0 "a read-only file in a writable dir can be removed" rm -f box/file.txt

# And a writable file in a read-only directory cannot be removed.
echo "data" > box/keep.txt
chmod 666 box/keep.txt
chmod 555 box
assert_status 1 "a writable file in r-x dir cannot be removed" rm -f box/keep.txt
assert_status 0 "but its content can still be changed" sh -c 'echo changed > box/keep.txt'

finish
