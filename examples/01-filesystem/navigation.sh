#!/usr/bin/env bash
# README 1.5: create, copy, move and remove a small project tree.
set -euo pipefail
source "$(dirname "$0")/../lib/assert.sh"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
cd "$work"

# mkdir -p creates every missing parent and is idempotent.
mkdir -p app/config app/logs
assert_status 0 "mkdir -p on an existing tree succeeds" mkdir -p app/config
assert_status 1 "plain mkdir on an existing dir fails" mkdir app/config

# Relative paths resolve against the current directory; .. walks up one level.
cd app/config
assert_eq "config" "$(basename "$PWD")" "cd into a relative path"
cd ../..
assert_eq "$work" "$PWD" "cd ../.. returns to the start"

# cp -a keeps mode bits and timestamps; plain cp resets the mtime to now.
printf '{"port": 8080}\n' > app/config/old.json
chmod 640 app/config/old.json
touch -d '2024-01-02 03:04:05' app/config/old.json
cp -a app app-backup
cp app/config/old.json plain-copy.json
assert_eq "$(stat -c %Y app/config/old.json)" "$(stat -c %Y app-backup/config/old.json)" "cp -a preserves mtime"
assert_eq "640" "$(stat -c %a app-backup/config/old.json)" "cp -a preserves the mode"
if [[ "$(stat -c %Y plain-copy.json)" -gt "$(stat -c %Y app/config/old.json)" ]]; then
  assert_eq "newer" "newer" "plain cp gives the copy a fresh mtime"
else
  assert_eq "newer" "same" "plain cp gives the copy a fresh mtime"
fi

# mv within one filesystem is a rename: the inode number does not change.
inode_before="$(stat -c %i app/config/old.json)"
mv app/config/old.json app/config/app.json
assert_eq "$inode_before" "$(stat -c %i app/config/app.json)" "mv keeps the inode (rename, not copy)"
assert_status 1 "the old name is gone" test -e app/config/old.json

# rm -r removes a tree; rm -f does not complain about missing files.
rm -r app-backup
assert_status 1 "rm -r removed the backup tree" test -d app-backup
assert_status 0 "rm -f on a missing file exits 0" rm -f does-not-exist
assert_status 1 "rm without -f on a missing file exits 1" rm does-not-exist

# touch creates an empty file or bumps the timestamp of an existing one.
touch app/.env
assert_eq "0" "$(stat -c %s app/.env)" "touch creates an empty file"

# ls -A shows dotfiles but not . and ..
assert_eq ".env config logs" "$(cd app && ls -A | tr '\n' ' ' | sed 's/ $//')" "ls -A lists hidden files"

finish
