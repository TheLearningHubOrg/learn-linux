#!/usr/bin/env bash
# Solution to README 2.13: a shared team directory with setgid, a read-only
# auditor through ACLs, and a one-command sudo rule.
#
# It creates users, a group and a sudoers drop-in, so it runs only as root AND
# only when LEARN_LINUX_ALLOW_SYSTEM_CHANGES=1 is set. CI runs it that way in a
# throwaway container:
#   docker run --rm -u root -e LEARN_LINUX_ALLOW_SYSTEM_CHANGES=1 IMAGE \
#     bash examples/02-permissions/exercise-shared-dir.sh
set -euo pipefail
source "$(dirname "$0")/../lib/assert.sh"

if ! is_root || [[ "${LEARN_LINUX_ALLOW_SYSTEM_CHANGES:-}" != 1 ]]; then
  skip "needs root and LEARN_LINUX_ALLOW_SYSTEM_CHANGES=1 (creates users and a sudo rule)"
  finish
  exit 0
fi
for tool in groupadd useradd setfacl visudo sudo; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    skip "$tool is not installed"
    finish
    exit 0
  fi
done

base="$(mktemp -d)"
dir="$base/webteam"
rule=/etc/sudoers.d/learn-linux-ana
cleanup() {
  rm -rf "$base" "$rule"
  for u in ana ben auditor; do userdel "$u" 2>/dev/null || true; done
  groupdel webteam 2>/dev/null || true
}
trap cleanup EXIT

# Run a command as another user (runuser on Debian/RHEL, su elsewhere).
as_user() {
  if command -v runuser >/dev/null 2>&1; then
    runuser -u "$1" -- sh -c "$2"
  else
    su -s /bin/sh "$1" -c "$2"
  fi
}

# 1. Group and users.
groupadd webteam
useradd -M -s /bin/sh -G webteam ana
useradd -M -s /bin/sh -G webteam ben
useradd -M -s /bin/sh auditor
assert_match 'webteam' "$(id -nG ana)" "ana is in webteam"

# 2. setgid directory: new files belong to webteam; others get nothing.
chmod 755 "$base"
mkdir "$dir"
chown root:webteam "$dir"
chmod 2770 "$dir"
assert_eq "drwxrws---" "$(stat -c %A "$dir")" "directory mode is 2770"

# 3. Read-only auditor, now and for files created later.
setfacl -m u:auditor:rX "$dir"
setfacl -d -m u:auditor:rX "$dir"

as_user ana "touch '$dir/a' && echo hello > '$dir/a'"
assert_eq "ana:webteam 660" "$(stat -c '%U:%G %a' "$dir/a")" "new file: owner ana, group webteam, 660"
assert_status 0 "ben can edit ana's file" as_user ben "echo more >> '$dir/a'"
assert_status 0 "auditor can read it" as_user auditor "cat '$dir/a'"
assert_status 1 "auditor cannot create files" as_user auditor "touch '$dir/x'"
assert_status 0 "ben can delete ana's file" as_user ben "rm '$dir/a'"

# 4. A sudo rule for one command, checked with visudo before it is installed.
printf 'ana ALL = (root) /usr/bin/systemctl restart nginx\n' > "$base/rule"
assert_match 'parsed OK' "$(visudo -c -f "$base/rule")" "visudo accepts the rule"
install -m 0440 -o root -g root "$base/rule" "$rule"
listing="$(sudo -l -U ana)"
assert_match 'systemctl restart nginx' "$listing" "sudo -l lists the restart command"
if [[ "$listing" == *"(ALL"* ]]; then
  assert_eq "no ALL rule" "found ALL" "ana has no broad rule"
else
  assert_eq "ok" "ok" "ana has no broad rule"
fi

finish
