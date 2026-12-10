#!/usr/bin/env bash
# Runs _doc_open (the Ctrl + click handler in .tmux.conf.local) on clicked words
# and checks what it asks tmux to open. tmux is a stand-in that only logs its
# arguments, so no server or client is needed. Usage: bash test-doc-open.sh
set -u
repo=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
sandbox="$(dirname "$repo")/.$(basename "$repo")-scratch/test-doc-open"
rm -rf "$sandbox" && mkdir -p "$sandbox/bin" "$sandbox/proj/doc" "$sandbox/proj/src"
log="$sandbox/tmux.log"
printf '#!/bin/sh\necho "$*" >> "%s"\n' "$log" > "$sandbox/bin/tmux" && chmod +x "$sandbox/bin/tmux"
cd "$sandbox/proj" && git init -q && echo '# r' > README.md && echo '# q' > doc/qualification-report.md && echo '<p>x</p>' > doc/page.html

fails=0
check() { if eval "$2"; then echo "ok   - $1"; else echo "FAIL - $1"; fails=$((fails + 1)); fi; }
# click <pane dir> <line> <clicked word>: runs _doc_open with the mouse on that word
click() {
  local x; x=$(awk -v l="$2" -v w="$3" 'BEGIN { print index(l, w) - 1 + 2 }')
  rm -f "$log"
  TMUX_PROGRAM="$sandbox/bin/tmux" TMUX_SOCKET= sh -c 'cut -c3- "$1" | sh -s _doc_open client0 @0 "$2" "$3" "" "$4"' \
    _ "$repo/.tmux.conf.local" "$1" "$x" "$2"
  out=$(cat "$log" 2>/dev/null)
}
line='Finish Phase 5 (G4): full -ea/-da + javadoc + JaCoCo >= 85% + OCI E2E sign-off + doc/qualification-report.md & README.md blueprints -> push to origin/main.'
p="$sandbox/proj"

click "$p" "$line" doc/qualification-report.md
check "relative path: Markdown in glow"         '[[ $out == *display-popup*"-d $p "*"DOC=./doc/qualification-report.md"*glow* ]]'
click "$p" "$line" README.md
check "bare name: Markdown in glow"             '[[ $out == *display-popup*"DOC=./README.md"*glow* ]]'
click "$p/src" "$line" doc/qualification-report.md
check "from a subdirectory: found at git root"  '[[ $out == *display-popup*"-d $p "*"DOC=./doc/qualification-report.md"*glow* ]]'
click "$p" "open doc/ to see" doc/
check "directory: lf popup"                     '[[ $out == *display-popup*"-d $p "*"DOC=./doc"*lf* ]]'
click "$p/src" "see doc for more" doc
check "directory from a subdirectory: lf"       '[[ $out == *display-popup*"-d $p "*"DOC=./doc"*lf* ]]'
click "$p" "$line" -ea/-da
check "word that is no file: nothing opened"    '[[ $out != *popup* && $out != *new-window* ]]'
click "$p" "see doc/page.html" doc/page.html
check "HTML: w3m, no Sixel without the feature" '[[ $out == *new-window*"IMG=-o display_image=0"* ]]'
check "HTML: w3m sees an xterm TERM, so it turns the mouse on" '[[ $out == *new-window*"TERM=xterm-256color"*w3m* ]]'
click "$p" "see missing.md" missing.md
check "missing Markdown: says so"               '[[ $out == *display-message*"no such file"* ]]'

[ "$fails" -eq 0 ] && rm -rf "$sandbox"
exit "$fails"
