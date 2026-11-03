#!/usr/bin/env bash
# README 2.7: POSIX ACLs grant access to one extra user or group without chmod 777.
set -euo pipefail
source "$(dirname "$0")/../lib/assert.sh"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
cd "$work"

if ! command -v setfacl >/dev/null 2>&1; then
  skip "setfacl is not installed (package: acl)"
  finish
  exit 0
fi

touch report.csv
chmod 640 report.csv
if ! setfacl -m "u:$(id -u):r" report.csv 2>/dev/null; then
  skip "this filesystem does not support POSIX ACLs"
  finish
  exit 0
fi

# Grant the group with GID 0 read access through an ACL entry.
setfacl -m g:0:r report.csv
acl="$(getfacl -n --omit-header report.csv)"
assert_match 'group:0:r--' "$acl" "named group entry was added"
assert_match 'mask::r--' "$acl" "a mask entry appears with the first named entry"

# ls marks files that carry an extended ACL with a trailing +.
assert_match '^-rw-r-----\+' "$(ls -l report.csv)" "ls -l shows + for ACLs"

# chmod on the group bits now edits the mask, which caps every named entry.
chmod g-r report.csv
assert_match 'group:0:r--[[:space:]]+#effective:---' "$(getfacl -n --omit-header report.csv)" "the mask limits named entries"

# Default ACLs on a directory are inherited by new files.
mkdir drop
setfacl -d -m g:0:rwx drop
touch drop/new.txt
assert_match 'group:0:rwx' "$(getfacl -n --omit-header drop/new.txt)" "new file inherits the default ACL"

# setfacl -b removes every extended entry.
setfacl -b report.csv
assert_status 1 "no + after setfacl -b" sh -c "ls -l report.csv | grep -q '^-.........+'"

finish
