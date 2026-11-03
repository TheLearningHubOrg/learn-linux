#!/usr/bin/env bash
# README 2.5: read account databases with the same field rules the system uses.
# Works on a fixture so the results are identical on every machine.
set -euo pipefail
source "$(dirname "$0")/../lib/assert.sh"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
cd "$work"

cat > passwd <<'EOF'
root:x:0:0:root:/root:/bin/bash
daemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin
www-data:x:33:33:www-data:/var/www:/usr/sbin/nologin
appsvc:x:998:998:API service:/var/lib/appsvc:/usr/sbin/nologin
alex:x:1000:1000:Alex Doe,,,:/home/alex:/bin/bash
sam:x:1001:1001::/home/sam:/bin/zsh
EOF

cat > group <<'EOF'
root:x:0:
sudo:x:27:alex
docker:x:999:alex,sam
alex:x:1000:
sam:x:1001:
EOF

# Fields: name:password:UID:GID:GECOS:home:shell
humans="$(awk -F: '$3 >= 1000 { print $1 }' passwd | tr '\n' ' ' | sed 's/ $//')"
assert_eq "alex sam" "$humans" "UID >= 1000 are regular users"

no_login="$(awk -F: '$7 ~ /nologin$/ { n++ } END { print n }' passwd)"
assert_eq "3" "$no_login" "three accounts cannot log in"

# The same lookup with a pure-bash read loop and IFS.
shell_of() {
  local want="$1" name shell
  while IFS=: read -r name _ _ _ _ _ shell; do
    if [[ "$name" == "$want" ]]; then
      echo "$shell"
      return 0
    fi
  done < passwd
  return 1
}
assert_eq "/bin/zsh" "$(shell_of sam)" "IFS=: read splits passwd fields"
assert_status 1 "unknown user returns 1" shell_of nobody-here

# Supplementary groups come from the fourth field of /etc/group.
groups_of() {
  awk -F: -v u="$1" '{ n = split($4, m, ","); for (i = 1; i <= n; i++) if (m[i] == u) print $1 }' group \
    | tr '\n' ' ' | sed 's/ $//'
}
assert_eq "sudo docker" "$(groups_of alex)" "alex is in sudo and docker"
assert_eq "docker" "$(groups_of sam)" "sam is only in docker"

# UID 0 is what makes an account root, not the name.
assert_eq "root" "$(awk -F: '$3 == 0 { print $1 }' passwd)" "only root has UID 0"

# On a live system, getent reads every configured source (files, LDAP, sssd).
if command -v getent >/dev/null 2>&1; then
  assert_match '^root:' "$(getent passwd root)" "getent passwd root finds root"
else
  skip "getent is not installed"
fi

# id reports the current identity.
assert_match '^uid=[0-9]+' "$(id)" "id prints uid=..."

finish
