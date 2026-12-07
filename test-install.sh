#!/usr/bin/env bash
# Runs install.sh against a throwaway HOME and checks it installs plain copies
# into $HOME, backs up old configs, and leaves ~/.tmux (plugins) and any running
# tmux server alone, and installs foot.ini (stdin mode clones the repository,
# so it sees committed files only). Package managers are stand-ins that only
# log what they were asked to do. Usage: bash test-install.sh
set -u
repo=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
sandbox="$(dirname "$repo")/.$(basename "$repo")-scratch/test-install"
rm -rf "$sandbox" && mkdir -p "$sandbox/home/.tmux/plugins/tmux-resurrect" "$sandbox/home/.config/tmux"
h="$sandbox/home"
echo keep > "$h/.tmux/plugins/tmux-resurrect/marker"
echo old > "$h/.tmux.conf"
echo keep > "$h/.config/tmux/other-file"
mkdir -p "$h/.config/foot" && echo old-foot > "$h/.config/foot/foot.ini"

# stand-ins: FAKE_UNAME (uname -s), FAKE_INSTALLED ("all" or package list),
# FAKE_UNAVAILABLE (packages apt does not have); calls are logged to $log
stubs="$sandbox/stubs" brewstub="$sandbox/brewstub" log="$sandbox/pkg.log"
mkdir -p "$stubs" "$brewstub"
stub() { printf '#!/bin/sh\n%s\n' "$2" > "$1"; chmod +x "$1"; }
stub "$stubs/uname" '[ "$1" = -s ] && { echo "${FAKE_UNAME:-Linux}"; exit; }; exec /usr/bin/uname "$@"'
stub "$stubs/dpkg-query" 'eval "p=\${$#}"; case " $FAKE_INSTALLED " in *" all "*|*" $p "*) echo "install ok installed";; *) exit 1;; esac'
stub "$stubs/apt-cache" 'case " $FAKE_UNAVAILABLE " in *" $2 "*) exit 100;; esac; echo "Package: $2"'
stub "$stubs/apt-get" 'echo "apt-get $*" >> "'"$log"'"'
stub "$stubs/sudo" 'echo "sudo $*" >> "'"$log"'"'
stub "$brewstub/brew" 'case "$1" in list) case " $FAKE_INSTALLED " in *" all "*|*" $3 "*) echo "$3 1.0";; *) exit 1;; esac;; *) echo "brew $*" >> "'"$log"'";; esac'
export PATH="$stubs:$PATH" FAKE_INSTALLED=all

fail=0
check() { if eval "$2"; then echo "ok   - $1"; else echo "FAIL - $1"; fail=1; fi; }

# TMUX is set to simulate running the installer from inside a tmux session
env -u XDG_CONFIG_HOME -u XDG_DATA_HOME HOME="$h" TMUX=/nonexistent,1,0 \
  bash "$repo/install.sh" > "$sandbox/out.txt" 2>&1
rc=$?

check "exits 0 when run inside tmux"            '[ "$rc" -eq 0 ]'
check "nothing installed when all is present"   '[ ! -e "$log" ]'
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

# dependencies: runs install.sh in a fresh HOME with the given environment,
# output in $out, package manager calls in $log
deps() {
  local d="$sandbox/deps"; rm -rf "$d" "$log"; mkdir -p "$d"
  env -u XDG_CONFIG_HOME -u XDG_DATA_HOME -u DISPLAY -u WAYLAND_DISPLAY HOME="$d" "$@" \
    bash "$repo/install.sh" > "$sandbox/deps.txt" 2>&1
  rc=$? out=$(cat "$sandbox/deps.txt"); cat "$sandbox/deps.txt" >> "$sandbox/out.txt"
}
logged() { grep -qxF -- "$1" "$log" 2>/dev/null; }

deps WAYLAND_DISPLAY=wayland-0 FAKE_INSTALLED="tmux git" FAKE_UNAVAILABLE=glow
check "debian: exits 0"                         '[ "$rc" -eq 0 ]'
check "debian: refreshes the package lists"     'logged "sudo apt-get update -qq"'
check "debian: installs what is missing"        'logged "sudo apt-get install -y perl less lsof jq python3 sysstat lm-sensors w3m libsixel-bin chafa xclip xsel foot fonts-ubuntu fonts-noto-color-emoji fonts-cantarell"'
check "debian: lists glow to install by hand"   'grep -q "glow.*charmbracelet/glow" <<< "$out"'
check "debian: still installs the config"       '[ -f "$sandbox/deps/.tmux.conf" ] && [ -f "$sandbox/deps/.config/foot/foot.ini" ]'

deps FAKE_INSTALLED="tmux git"
check "debian, no desktop: skips desktop packages" 'logged "sudo apt-get install -y perl less lsof jq python3 sysstat lm-sensors glow w3m libsixel-bin chafa"'
check "debian, no desktop: lists them by hand"  'grep -q "xclip xsel foot fonts-ubuntu" <<< "$out"'

deps WAYLAND_DISPLAY=wayland-0 FAKE_INSTALLED=all
check "debian, all present: installs nothing"  '[ ! -e "$log" ]'

deps INSTALL_DEPS=false FAKE_INSTALLED=
check "INSTALL_DEPS=false: installs nothing"   '[ "$rc" -eq 0 ] && [ ! -e "$log" ]'

deps PATH="$brewstub:$PATH" FAKE_UNAME=Darwin FAKE_INSTALLED=git
check "macos: exits 0"                          '[ "$rc" -eq 0 ]'
check "macos: brew installs what is missing"    'logged "brew install tmux glow w3m libsixel chafa jq python"'
check "macos: no apt"                           '! grep -q apt-get "$log"'
check "macos: no foot.ini"                      '[ ! -e "$sandbox/deps/.config/foot/foot.ini" ] && [ -f "$sandbox/deps/.tmux.conf" ]'
check "macos: suggests a Sixel terminal"        'grep -q "iTerm2" <<< "$out"'

deps FAKE_UNAME=Darwin FAKE_INSTALLED=
check "macos, no brew: exits 0"                 '[ "$rc" -eq 0 ] && [ -f "$sandbox/deps/.tmux.conf" ]'
check "macos, no brew: points to Homebrew"      'grep -q "https://brew.sh" <<< "$out"'

[ "$fail" -eq 0 ] || { echo "--- install.sh output:"; cat "$sandbox/out.txt"; }
rm -rf "$sandbox"; rmdir "$(dirname "$sandbox")" 2>/dev/null
exit "$fail"
