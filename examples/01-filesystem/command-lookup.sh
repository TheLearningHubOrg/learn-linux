#!/usr/bin/env bash
# README 1.7: how the shell decides what a command name means.
set -euo pipefail
source "$(dirname "$0")/../lib/assert.sh"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
cd "$work"

assert_eq "builtin" "$(type -t cd)" "cd is a shell builtin"
assert_eq "keyword" "$(type -t if)" "if is a reserved word"
assert_eq "file" "$(type -t ls)" "ls is a file found on PATH"

greet() { echo "function wins"; }
assert_eq "function" "$(type -t greet)" "greet is a shell function"

# command -v prints the path the shell would run (prefer it over `which`).
assert_match '/ls$' "$(command -v ls)" "command -v ls prints a path"
assert_status 1 "command -v fails for unknown names" command -v no-such-command-here

# PATH is searched left to right; the first match wins.
mkdir bin
printf '#!/usr/bin/env bash\necho "local hello"\n' > bin/hello
chmod +x bin/hello
assert_status 127 "hello is not found before PATH changes" bash -c hello
assert_eq "local hello" "$(PATH="$work/bin:$PATH" bash -c hello)" "prepending a dir to PATH finds bin/hello"

# A function named like a binary shadows it; `command` skips functions.
ls() { echo "shadowed"; }
assert_eq "shadowed" "$(ls)" "a function shadows the ls binary"
assert_match 'bin' "$(command ls "$work")" "command ls bypasses the function"
unset -f ls

# A file without the execute bit is found but cannot run: exit 126.
printf '#!/usr/bin/env bash\necho hi\n' > bin/noexec
chmod 644 bin/noexec
# Even root cannot execute a file that has no execute bit at all.
if [[ "$(uname -s)" != Linux ]]; then
  skip "exit 126 check needs Linux file modes"
else
  assert_status 126 "running a non-executable file gives 126" "$work/bin/noexec"
fi

finish
