#!/usr/bin/env bash
# Runs the brow6el wrapper in a pseudo-terminal against a stand-in brow6el
# build and a stand-in w3m, and checks which one it starts: brow6el when the
# terminal shows Sixel or Kitty graphics, w3m otherwise. Needs bwrap and
# script (util-linux). Usage: bash test-brow6el.sh
set -u
repo=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
sandbox="$(dirname "$repo")/.$(basename "$repo")-scratch/test-brow6el"
rm -rf "$sandbox" && mkdir -p "$sandbox/home/current/build" "$sandbox/bin" "$sandbox/docs"
printf '#!/bin/sh\necho "BROW6EL $*"\n' > "$sandbox/home/current/build/brow6el"
printf '#!/bin/sh\necho "W3M $*"\n' > "$sandbox/bin/w3m"
chmod +x "$sandbox/home/current/build/brow6el" "$sandbox/bin/w3m"
echo '<p>x</p>' > "$sandbox/docs/page.html"

fails=0
check() { if eval "$2"; then echo "ok   - $1"; else echo "FAIL - $1"; fails=$((fails + 1)); fi; }
# run <env...>: the wrapper in a pty that answers nothing (no Sixel in DA1)
run() {
  out=$(cd "$sandbox/docs" && env -u TMUX -u TMUX_PANE -u TERM_PROGRAM PATH="$sandbox/bin:$PATH" BROW6EL_HOME="$sandbox/home" "$@" \
    script -qec "'$repo/brow6el/brow6el' page.html" /dev/null < /dev/null 2>&1 | tr -d '\r')
}

run TERM=foot
check "no graphics: w3m opens the file"         '[[ $out == *"W3M ./page.html"* || $out == *"W3M page.html"* ]] && [[ $out != *BROW6EL* ]]'
# a terminal that answers the Device Attributes query with Sixel (4), as Foot does
out=$(cd "$sandbox/docs" && env -u TMUX -u TMUX_PANE -u TERM_PROGRAM TERM=foot PATH="$sandbox/bin:$PATH" BROW6EL_HOME="$sandbox/home" \
  python3 -I -c '
import os, pty, sys
pid, fd = pty.fork()
if pid == 0:
    os.execv(sys.argv[1], sys.argv[1:])
out = b""
while True:
    try: chunk = os.read(fd, 4096)
    except OSError: break
    if not chunk: break
    if b"\033[c" in chunk: os.write(fd, b"\033[?62;4;22c")
    out += chunk
sys.stdout.write(out.decode(errors="replace"))
' "$repo/brow6el/brow6el" page.html 2>&1 | tr -d '\r')
check "Sixel in Device Attributes: brow6el"     '[[ $out == *BROW6EL* && $out != *W3M* ]]'
run TERM=xterm-kitty
check "kitty terminal: brow6el"                 '[[ $out == *"BROW6EL file://$sandbox/docs/page.html"* ]]'
run TERM=xterm-256color TERM_PROGRAM=WezTerm
check "WezTerm: brow6el"                        '[[ $out == *BROW6EL* ]]'
run TERM=foot BROW6EL_FORCE=1
check "BROW6EL_FORCE=1: brow6el without asking" '[[ $out == *BROW6EL* ]]'

[ "$fails" -eq 0 ] && rm -rf "$sandbox"
exit "$fails"
