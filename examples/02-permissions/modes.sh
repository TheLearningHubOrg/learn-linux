#!/usr/bin/env bash
# README 2.2-2.4 and 2.6: octal modes, symbolic chmod, special bits and umask.
set -euo pipefail
source "$(dirname "$0")/../lib/assert.sh"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
cd "$work"

# to_octal "rwxr-x---" -> 750. Each triad is r=4, w=2, x=1.
to_octal() {
  local perms="$1" out="" i triad value
  for i in 0 3 6; do
    triad="${perms:i:3}"
    value=0
    [[ "${triad:0:1}" == r ]] && value=$((value + 4))
    [[ "${triad:1:1}" == w ]] && value=$((value + 2))
    [[ "${triad:2:1}" == x ]] && value=$((value + 1))
    out+="$value"
  done
  echo "$out"
}

assert_eq "755" "$(to_octal rwxr-xr-x)" "rwxr-xr-x is 755"
assert_eq "640" "$(to_octal rw-r-----)" "rw-r----- is 640"
assert_eq "600" "$(to_octal rw-------)" "rw------- is 600"

# chmod with octal, then read the mode back with stat.
touch deploy.sh
chmod 750 deploy.sh
assert_eq "750" "$(stat -c %a deploy.sh)" "chmod 750 sets 750"
assert_eq "-rwxr-x---" "$(stat -c %A deploy.sh)" "stat %A shows the symbolic form"
assert_eq "$(stat -c %a deploy.sh)" "$(to_octal "$(stat -c %A deploy.sh | cut -c2-)")" "to_octal agrees with stat"

# Symbolic chmod edits bits relative to the current mode.
chmod g-x,o+r deploy.sh
assert_eq "744" "$(stat -c %a deploy.sh)" "g-x,o+r turns 750 into 744"
chmod a=r,u+w deploy.sh
assert_eq "644" "$(stat -c %a deploy.sh)" "a=r,u+w gives 644"

# Capital X adds execute only to directories (and files already executable by someone).
mkdir -p site/css
touch site/index.html site/css/main.css
chmod -R u=rwX,go=rX site
assert_eq "755" "$(stat -c %a site/css)" "X gives directories execute"
assert_eq "644" "$(stat -c %a site/index.html)" "X leaves plain files non-executable"

# Special bits: setuid 4, setgid 2, sticky 1 (the leading octal digit).
touch tool
chmod 4755 tool
assert_eq "-rwsr-xr-x" "$(stat -c %A tool)" "4755 shows s in the owner execute slot"
chmod 4644 tool
assert_eq "-rwSr--r--" "$(stat -c %A tool)" "capital S means setuid without execute"
mkdir shared uploads
chmod 2775 shared
assert_eq "drwxrwsr-x" "$(stat -c %A shared)" "2775 sets setgid on a directory"
chmod 1777 uploads
assert_eq "drwxrwxrwt" "$(stat -c %A uploads)" "1777 sets the sticky bit"

# umask removes bits from the default 666 (files) and 777 (directories).
(
  umask 027
  touch from-umask.txt
  mkdir from-umask.d
)
assert_eq "640" "$(stat -c %a from-umask.txt)" "umask 027 gives files 640"
assert_eq "750" "$(stat -c %a from-umask.d)" "umask 027 gives directories 750"
(
  umask 077
  touch private.txt
)
assert_eq "600" "$(stat -c %a private.txt)" "umask 077 gives files 600"

# umask never adds execute: a new file is never created executable by touch.
(
  umask 000
  touch open.txt
)
assert_eq "666" "$(stat -c %a open.txt)" "umask 000 still leaves files at 666"

finish
