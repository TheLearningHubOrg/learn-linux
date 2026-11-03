#!/usr/bin/env bash
# README 1.6: inodes, hard links and symbolic links.
set -euo pipefail
source "$(dirname "$0")/../lib/assert.sh"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
cd "$work"

echo "v1" > original.txt
assert_eq "1" "$(stat -c %h original.txt)" "a new file has one hard link"

# A hard link is a second name for the same inode.
ln original.txt hard.txt
assert_eq "$(stat -c %i original.txt)" "$(stat -c %i hard.txt)" "hard link shares the inode"
assert_eq "2" "$(stat -c %h original.txt)" "link count is now 2"

# A symlink is its own inode whose content is a path string.
ln -s original.txt soft.txt
assert_status 0 "soft.txt is a symlink" test -L soft.txt
assert_eq "original.txt" "$(readlink soft.txt)" "readlink prints the stored path"
if [[ "$(stat -c %i soft.txt)" != "$(stat -c %i original.txt)" ]]; then
  assert_eq "different" "different" "symlink has its own inode"
else
  assert_eq "different" "same" "symlink has its own inode"
fi

# Writing through any name changes the shared data.
echo "v2" > hard.txt
assert_eq "v2" "$(cat original.txt)" "write via hard link shows in original"
assert_eq "v2" "$(cat soft.txt)" "symlink follows to the same data"

# Deleting the original name: the hard link keeps the data, the symlink dangles.
rm original.txt
assert_eq "v2" "$(cat hard.txt)" "data survives while one hard link remains"
assert_eq "1" "$(stat -c %h hard.txt)" "link count dropped to 1"
assert_status 0 "soft.txt still exists as a link" test -L soft.txt
assert_status 1 "but its target is gone (dangling)" test -e soft.txt

# Hard links to directories are refused; symlinks to directories are fine.
mkdir dir
assert_status 1 "ln refuses a hard link to a directory" ln dir dir-hard
assert_status 0 "ln -s to a directory works" ln -s dir dir-soft

# A directory's link count is 2 + number of subdirectories (. and each child's ..).
mkdir dir/a dir/b
assert_eq "4" "$(stat -c %h dir)" "dir with two subdirs has link count 4"

# Relative symlinks resolve from the link's own directory, not from $PWD.
mkdir -p conf/live
echo "on" > conf/feature.flag
ln -s ../feature.flag conf/live/feature.flag
assert_eq "on" "$(cat conf/live/feature.flag)" "relative symlink resolves from its directory"
assert_eq "$work/conf/feature.flag" "$(readlink -f conf/live/feature.flag)" "readlink -f resolves the full path"

finish
