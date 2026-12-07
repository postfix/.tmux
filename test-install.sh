#!/usr/bin/env bash
# Runs install.sh against a throwaway HOME and checks it installs plain copies
# into $HOME, backs up old configs, and leaves ~/.tmux (plugins) and any running
# tmux server alone, and installs foot.ini (stdin mode clones the repository,
# so it sees committed files only). Usage: bash test-install.sh
set -u
repo=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
sandbox="$(dirname "$repo")/.$(basename "$repo")-scratch/test-install"
rm -rf "$sandbox" && mkdir -p "$sandbox/home/.tmux/plugins/tmux-resurrect" "$sandbox/home/.config/tmux"
h="$sandbox/home"
echo keep > "$h/.tmux/plugins/tmux-resurrect/marker"
echo old > "$h/.tmux.conf"
echo keep > "$h/.config/tmux/other-file"
mkdir -p "$h/.config/foot" && echo old-foot > "$h/.config/foot/foot.ini"

fail=0
check() { if eval "$2"; then echo "ok   - $1"; else echo "FAIL - $1"; fail=1; fi; }

# TMUX is set to simulate running the installer from inside a tmux session
env -u XDG_CONFIG_HOME -u XDG_DATA_HOME HOME="$h" TMUX=/nonexistent,1,0 \
  bash "$repo/install.sh" > "$sandbox/out.txt" 2>&1
rc=$?

check "exits 0 when run inside tmux"            '[ "$rc" -eq 0 ]'
check "~/.tmux.conf is a regular file"          '[ -f "$h/.tmux.conf" ] && [ ! -L "$h/.tmux.conf" ]'
check "~/.tmux.conf matches the repo"           'cmp -s "$h/.tmux.conf" "$repo/.tmux.conf"'
check "~/.tmux.conf.local matches the repo"     'cmp -s "$h/.tmux.conf.local" "$repo/.tmux.conf.local"'
check "old ~/.tmux.conf backed up"              'grep -qx old "$h"/.tmux.conf.[0-9]*'
check "~/.tmux plugins untouched"               '[ -f "$h/.tmux/plugins/tmux-resurrect/marker" ]'
check "~/.config/tmux untouched"                '[ -f "$h/.config/tmux/other-file" ]'
check "bundled plugins installed"               '( for p in tpm/tpm tmux-resurrect/resurrect.tmux tmux-continuum/continuum.tmux tmux-cpu/cpu.tmux tmux-assistant-resurrect/tmux-assistant-resurrect.tmux; do [ -f "$h/.tmux/plugins/$p" ] || exit 1; done )'
check "no oh-my-tmux clone made"                '[ ! -e "$h/.local/share/tmux/oh-my-tmux" ]'
check "foot.ini matches the repo"               'cmp -s "$h/.config/foot/foot.ini" "$repo/foot/foot.ini"'
check "old foot.ini backed up"                  'grep -qx old-foot "$h"/.config/foot/foot.ini.[0-9]*'

# script read from stdin (curl | bash) in a directory holding tmux configs:
# must clone the repository, not treat that directory as the checkout
h2="$sandbox/home2"; mkdir -p "$h2"; echo old > "$h2/.tmux.conf"; echo old > "$h2/.tmux.conf.local"
(cd "$h2" && env -u XDG_CONFIG_HOME -u XDG_DATA_HOME -u TMUX HOME="$h2" OH_MY_TMUX_REPOSITORY="$repo" \
  bash -s < "$repo/install.sh" >> "$sandbox/out.txt" 2>&1)
rc=$?
check "stdin mode exits 0"                      '[ "$rc" -eq 0 ]'
check "stdin mode clones the repository"        '[ -f "$h2/.local/share/tmux/oh-my-tmux/.tmux.conf" ]'
check "stdin mode installs the clone"           'cmp -s "$h2/.tmux.conf" "$h2/.local/share/tmux/oh-my-tmux/.tmux.conf"'
check "stdin mode installs foot.ini"            'cmp -s "$h2/.config/foot/foot.ini" "$h2/.local/share/tmux/oh-my-tmux/foot/foot.ini"'
check "no foot.ini backup when none existed"    '! ls "$h2"/.config/foot/foot.ini.[0-9]* >/dev/null 2>&1'

[ "$fail" -eq 0 ] || { echo "--- install.sh output:"; cat "$sandbox/out.txt"; }
rm -rf "$sandbox"; rmdir "$(dirname "$sandbox")" 2>/dev/null
exit "$fail"
