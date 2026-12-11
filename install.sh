#!/usr/bin/env bash
# Oh my tmux!
# 💛🩷💙🖤❤️🤍
# https://github.com/gpakosz/.tmux
# (‑●‑●)> dual licensed under the WTFPL v2 license and the MIT license,
#         without any warranty.
#         Copyright 2012— Gregory Pakosz (@gpakosz).
#
# ------------------------------------------------------------------------------
# 🚨 PLEASE REVIEW THE CONTENT OF THIS FILE BEFORE BLINDING PIPING TO CURL
# ------------------------------------------------------------------------------
{
if [ ${EUID:-$(id -u)} -eq 0 ]; then
  printf '❌ Do not execute this script as root!\n' >&2 && exit 1
fi

if [ -z "$BASH_VERSION" ]; then
  printf '❌ This installation script requires bash\n' >&2 && exit 1
fi

is_true() {
  case "$1" in
    true|yes|1)
      return 0
      ;;
    *)
      return 1
      ;;
  esac
}

# collects what install_dependencies cannot install, printed at the end
by_hand() {
  BY_HAND="$BY_HAND   • $1"$'\n'
}

# Installs the tools the configuration uses, only the missing ones: apt on
# Debian / Ubuntu, Homebrew on macOS. Never stops the installation: anything it
# cannot install goes to the "install by hand" list. INSTALL_DEPS=false skips it.
install_dependencies() {
  is_true "${INSTALL_DEPS:-true}" || return 0
  local pkg pkgs desktop missing= available=
  case "$(uname -s)" in
    Darwin)
      # perl, less, lsof, iostat, vim and file come with macOS; pbcopy is the clipboard
      pkgs="tmux git glow w3m libsixel chafa lf neomutt jq python"
      if ! command -v brew > /dev/null 2>&1; then
        by_hand "Homebrew (https://brew.sh), then run install.sh again; it installs: $pkgs"
      else
        for pkg in $pkgs; do
          brew list --versions "$pkg" > /dev/null 2>&1 || missing="$missing $pkg"
        done
        if [ -n "$missing" ]; then
          printf '📦 brew install%s\n' "$missing" >&2
          is_true "$DRY_RUN" || brew install $missing || by_hand "brew install$missing (failed above)"
        fi
      fi
      by_hand "a terminal that shows Sixel images in tmux: iTerm2 3.5+ or WezTerm (brew install --cask iterm2)"
      ;;
    Linux)
      if ! command -v apt-get > /dev/null 2>&1; then
        by_hand "no apt-get: install the tools in README.md's requirements table with your package manager"
        return 0
      fi
      pkgs="tmux git perl less lsof jq python3 sysstat lm-sensors vim file glow w3m libsixel-bin chafa lf neomutt"
      desktop="xclip xsel libsecret-tools foot fonts-ubuntu fonts-noto-color-emoji fonts-cantarell bubblewrap"
      if [ -n "${WAYLAND_DISPLAY:-}${DISPLAY:-}" ]; then
        pkgs="$pkgs $desktop"
      else
        by_hand "on a desktop: $desktop (clipboard, Foot terminal and its fonts; skipped: no graphical session)"
      fi
      for pkg in $pkgs; do
        dpkg-query -W -f='${Status}' "$pkg" 2>/dev/null | grep -q 'ok installed' || missing="$missing $pkg"
      done
      [ -n "$missing" ] || return 0
      if ! command -v sudo > /dev/null 2>&1; then
        by_hand "as root: apt-get update && apt-get install$missing"
        return 0
      fi
      is_true "$DRY_RUN" || sudo apt-get update -qq || by_hand "sudo apt-get update (failed above)"
      for pkg in $missing; do
        if apt-cache show "$pkg" > /dev/null 2>&1; then
          available="$available $pkg"
        elif [ "$pkg" = glow ]; then
          by_hand "glow: not in your apt sources, see https://github.com/charmbracelet/glow#installation"
        elif [ "$pkg" = lf ]; then
          by_hand "lf: not in your apt sources, see https://github.com/gokcehan/lf#installation"
        else
          by_hand "$pkg: not in your apt sources"
        fi
      done
      if [ -n "$available" ]; then
        printf '📦 sudo apt-get install -y%s\n' "$available" >&2
        is_true "$DRY_RUN" || sudo apt-get install -y $available || by_hand "sudo apt-get install$available (failed above)"
      fi
      command -v nvidia-smi > /dev/null 2>&1 ||
        by_hand "nvidia-smi: comes with the NVIDIA driver; only for the GPU fields, on a machine with an NVIDIA GPU"
      ;;
    *)
      by_hand "install the tools in README.md's requirements table with your package manager"
      ;;
  esac
}

# Installs the missing dependencies, then plain copies of .tmux.conf and
# .tmux.conf.local into $HOME, the vim, w3m, lf and NeoMutt configs, brow6el (Linux), the bundled plugins into
# ~/.tmux/plugins, clones of the patched resurrect forks there and, on Linux,
# the Foot and glow configs into ~/.config. Never moves ~/.tmux (tpm plugins live there) and never talks to a running tmux
# server, so open sessions and tmux-resurrect saves are left alone.
install() {
  printf '🎢 Installing Oh my tmux! Buckle up!\n' >&2
  printf '\n' >&2
  BY_HAND=
  install_dependencies

  for cmd in tmux git perl sed awk; do
    if ! command -v "$cmd" > /dev/null 2>&1; then
      printf '❌ %s is not installed\n' "$cmd" >&2 && exit 1
    fi
  done
  now="$(date +'%Y%m%d%H%M%S').$$"
  tilde=${HOME:+'~'}

  TMUX_CONF="$HOME/.tmux.conf"
  TMUX_CONF_LOCAL="$TMUX_CONF.local"

  # run from a checkout: install that checkout; otherwise clone the repository
  # (BASH_SOURCE is empty when the script is read from stdin, e.g. curl | bash)
  src=
  [ -f "${BASH_SOURCE[0]:-}" ] && src=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
  if [ -n "$src" ] && [ -f "$src/.tmux.conf" ] && [ -f "$src/.tmux.conf.local" ]; then
    printf '✅ Using checkout %s\n' "${src/#"$HOME"/$tilde}" >&2
  else
    OH_MY_TMUX_CLONE_PATH="${XDG_DATA_HOME:-$HOME/.local/share}/mydots"
    OH_MY_TMUX_REPOSITORY=${OH_MY_TMUX_REPOSITORY:-https://github.com/postfix/mydots.git}
    printf '⬇️ Cloning %s → %s\n' "$OH_MY_TMUX_REPOSITORY" "${OH_MY_TMUX_CLONE_PATH/#"$HOME"/$tilde}" >&2
    if ! is_true "$DRY_RUN"; then
      mkdir -p "$(dirname "$OH_MY_TMUX_CLONE_PATH")"
      rm -rf "$OH_MY_TMUX_CLONE_PATH.new"
      trap 'rm -rf "$OH_MY_TMUX_CLONE_PATH.new"' EXIT
      if ! git clone -q --single-branch "$OH_MY_TMUX_REPOSITORY" "$OH_MY_TMUX_CLONE_PATH.new"; then
        printf '❌ Failed to clone Oh my tmux! repository\n' >&2 && exit 1
      fi
      if [ -d "$OH_MY_TMUX_CLONE_PATH" ] && ! mv "$OH_MY_TMUX_CLONE_PATH" "$OH_MY_TMUX_CLONE_PATH.$now"; then
        printf '❌ Failed to back up %s\n' "${OH_MY_TMUX_CLONE_PATH/#"$HOME"/$tilde}" >&2 && exit 1
      fi
      if ! mv "$OH_MY_TMUX_CLONE_PATH.new" "$OH_MY_TMUX_CLONE_PATH"; then
        printf '❌ Failed to move %s.new → %s\n' "${OH_MY_TMUX_CLONE_PATH/#"$HOME"/$tilde}" "${OH_MY_TMUX_CLONE_PATH/#"$HOME"/$tilde}" >&2 && exit 1
      fi
      trap - EXIT
    fi
    src="$OH_MY_TMUX_CLONE_PATH"
  fi

  # back up existing configs; tmux would also read the XDG ones, so move them aside
  printf '\n' >&2
  for conf in "$TMUX_CONF" \
              "$TMUX_CONF_LOCAL" \
              "${XDG_CONFIG_HOME:-$HOME/.config}/tmux/tmux.conf" \
              "${XDG_CONFIG_HOME:-$HOME/.config}/tmux/tmux.conf.local"; do
    if [ -L "$conf" ]; then
      printf '⚠️ %s symlink exists, removing → 🗑️\n' "${conf/#"$HOME"/$tilde}" >&2
      is_true "$DRY_RUN" || rm -f "$conf"
    elif [ -f "$conf" ]; then
      if ! is_true "$DRY_RUN" && ! mv "$conf" "$conf.$now"; then
        printf '❌ %s file exists, failed to back up → %s\n' "${conf/#"$HOME"/$tilde}" "${conf/#"$HOME"/$tilde}.$now" >&2 && exit 1
      fi
      printf '⚠️ %s file exists, made a backup → %s\n' "${conf/#"$HOME"/$tilde}" "${conf/#"$HOME"/$tilde}.$now" >&2
    fi
  done

  for pair in ".tmux.conf:$TMUX_CONF" ".tmux.conf.local:$TMUX_CONF_LOCAL"; do
    from="$src/${pair%%:*}" to="${pair#*:}"
    if ! is_true "$DRY_RUN" && ! cp "$from" "$to"; then
      printf '❌ Failed to copy %s → %s\n' "${from/#"$HOME"/$tilde}" "${to/#"$HOME"/$tilde}" >&2 && exit 1
    fi
    printf '✅ Copied %s → %s\n' "${from/#"$HOME"/$tilde}" "${to/#"$HOME"/$tilde}" >&2
  done

  # the other configs, each backed up like the tmux ones when it differs; Foot
  # is Linux only, and glow on macOS reads its config from elsewhere
  config="${XDG_CONFIG_HOME:-$HOME/.config}"
  for pair in "vim/vimrc:$HOME/.vimrc" "w3m/config:$HOME/.w3m/config" \
              "foot/foot.ini:$config/foot/foot.ini:Linux" "glow/glow.yml:$config/glow/glow.yml:Linux" \
              "lf/lfrc:$config/lf/lfrc" "neomutt/neomuttrc:$config/neomutt/neomuttrc" \
              "neomutt/mailcap:$config/neomutt/mailcap" "neomutt/gmail.muttrc:$config/neomutt/gmail.muttrc" \
              "brow6el/brow6el:$HOME/.local/bin/brow6el:Linux" "brow6el/brow6el-update:$HOME/.local/bin/brow6el-update:Linux" \
              "brow6el/brow6el-update.service:$config/systemd/user/brow6el-update.service:Linux" \
              "brow6el/brow6el-update.timer:$config/systemd/user/brow6el-update.timer:Linux"; do
    from="$src/${pair%%:*}" to="${pair#*:}" only=
    case "$to" in *:Linux) to="${to%:Linux}" only=Linux ;; esac
    [ -f "$from" ] || continue
    [ -z "$only" ] || [ "$(uname -s)" = "$only" ] || continue
    if [ -f "$to" ] && ! cmp -s "$from" "$to"; then
      if ! is_true "$DRY_RUN" && ! mv "$to" "$to.$now"; then
        printf '❌ %s file exists, failed to back up → %s\n' "${to/#"$HOME"/$tilde}" "${to/#"$HOME"/$tilde}.$now" >&2 && exit 1
      fi
      printf '⚠️ %s file exists, made a backup → %s\n' "${to/#"$HOME"/$tilde}" "${to/#"$HOME"/$tilde}.$now" >&2
    fi
    if ! is_true "$DRY_RUN" && ! { mkdir -p "$(dirname "$to")" && cp "$from" "$to"; }; then
      printf '❌ Failed to copy %s → %s\n' "${from/#"$HOME"/$tilde}" "${to/#"$HOME"/$tilde}" >&2 && exit 1
    fi
    printf '✅ Copied %s → %s\n' "${from/#"$HOME"/$tilde}" "${to/#"$HOME"/$tilde}" >&2
  done

  # brow6el: the weekly update timer is enabled the way systemctl --user
  # enable does it (a link; systemd picks it up at the next login); the
  # first build is by hand, it downloads about 300 MB and compiles
  if [ "$(uname -s)" = Linux ]; then
    wants="$config/systemd/user/timers.target.wants"
    is_true "$DRY_RUN" || { mkdir -p "$wants" && ln -sfn ../brow6el-update.timer "$wants/brow6el-update.timer"; } ||
      by_hand "systemctl --user enable brow6el-update.timer"
    [ -e "${XDG_DATA_HOME:-$HOME/.local/share}/brow6el/current" ] ||
      by_hand "brow6el (HTML in Chromium, sandboxed): run ~/.local/bin/brow6el-update once"
  fi

  # NeoMutt's account files hold the person's Gmail addresses: account 1 is
  # made from the example only when missing, never overwritten, never in the
  # repository; more accounts are copies the person makes (README.md)
  account="$config/neomutt/accounts/1.muttrc"
  if [ -f "$src/neomutt/account.muttrc.example" ] && [ ! -f "$account" ]; then
    if ! is_true "$DRY_RUN" && ! { mkdir -p "$(dirname "$account")" && cp "$src/neomutt/account.muttrc.example" "$account"; }; then
      printf '❌ Failed to create %s\n' "${account/#"$HOME"/$tilde}" >&2 && exit 1
    fi
    printf '✅ Created %s: put your Gmail address and app password in it\n' "${account/#"$HOME"/$tilde}" >&2
  fi
  # NeoMutt does not create its message cache folder (neomuttrc does too, on start)
  is_true "$DRY_RUN" || mkdir -p "$HOME/.cache/neomutt/bodies" || by_hand "mkdir -p ~/.cache/neomutt/bodies"

  # bundled tpm + plugins: merged into ~/.tmux/plugins so other plugins stay;
  # a plugin there that is a git checkout keeps the person's own commits and
  # edits, so it is left alone
  if [ -d "$src/plugins" ]; then
    copied=
    for plugin in "$src"/plugins/*/; do
      plugin=$(basename "$plugin") to="$HOME/.tmux/plugins/$plugin"
      if [ -d "$to/.git" ]; then
        printf '⚠️ ~/.tmux/plugins/%s is a git checkout, left alone (update it with git)\n' "$plugin" >&2
        continue
      fi
      if ! is_true "$DRY_RUN" && ! { mkdir -p "$to" && cp -a "$src/plugins/$plugin/." "$to/"; }; then
        printf '❌ Failed to copy plugin %s → ~/.tmux/plugins\n' "$plugin" >&2 && exit 1
      fi
      copied="$copied $plugin"
    done
    [ -z "$copied" ] || printf '✅ Copied plugins (%s) → ~/.tmux/plugins\n' "${copied# }" >&2
  fi

  # tmux-resurrect and tmux-assistant-resurrect come from the postfix forks,
  # patched for tmux control-mode clients (litty, iTerm2): cloned when
  # missing, a git checkout is left alone, an old copied folder is backed up
  forks=${MYDOTS_PLUGIN_FORKS:-https://github.com/postfix}
  for plugin in tmux-resurrect tmux-assistant-resurrect; do
    to="$HOME/.tmux/plugins/$plugin"
    if [ -d "$to/.git" ]; then
      printf '⚠️ ~/.tmux/plugins/%s is a git checkout, left alone (update it with git)\n' "$plugin" >&2
      continue
    fi
    if [ -e "$to" ]; then
      if ! is_true "$DRY_RUN" && ! mv "$to" "$to.$now"; then
        printf '❌ Failed to back up ~/.tmux/plugins/%s\n' "$plugin" >&2 && exit 1
      fi
      printf '⚠️ ~/.tmux/plugins/%s is not a git checkout, made a backup → ~/.tmux/plugins/%s.%s\n' "$plugin" "$plugin" "$now" >&2
    fi
    printf '⬇️ Cloning %s/%s → ~/.tmux/plugins/%s\n' "$forks" "$plugin" "$plugin" >&2
    if ! is_true "$DRY_RUN" && ! { mkdir -p "$HOME/.tmux/plugins" && git clone -q "$forks/$plugin" "$to"; }; then
      by_hand "git clone $forks/$plugin ~/.tmux/plugins/$plugin (failed above), or <prefix> I in tmux"
    fi
  done

  printf '\n' >&2
  printf '🎉 Oh my tmux! successfully installed 🎉\n' >&2
  printf '   Running tmux servers were not touched. To load the new config:\n' >&2
  printf '     • in a running server: tmux source ~/.tmux.conf\n' >&2
  printf '     • or start tmux; the plugins are already installed\n' >&2
  if [ -n "$BY_HAND" ]; then
    printf '\n' >&2
    printf '👉 Install by hand:\n%s' "$BY_HAND" >&2
  fi
}

if [ -p /dev/stdin ]; then
  printf '✋ STOP\n' >&2
  printf '   🤨 It looks like you are piping commands from the internet to your shell!\n' >&2
  if ! : 2>/dev/null < /dev/tty; then
    printf '   ⛔️ No terminal available to review the script...\n' >&2
    printf '      → Download install.sh and run it directly instead of piping to bash\n' >&2
    exit 1
  else
    printf "   🙏 Please take the time to review what's going to be executed...\n" >&2
  fi

  (
    printf '\n' >&2

    self() {
      printf '# Oh my tmux!\n'
      printf '# 💛🩷💙🖤❤️🤍\n'
      printf '# https://github.com/gpakosz/.tmux\n'
      printf '\n'

      declare -f is_true by_hand install_dependencies install
    }

    while :; do
      printf '   Do you want to review the content? [Yes/No/Cancel] > ' >&2
      if ! read -r answer; then
        printf '\n⛔️ Installation aborted...\n' >&2 && exit 1
      fi
      case $(printf '%s\n' "$answer" | tr '[:upper:]' '[:lower:]') in
        y|yes)
          if command -v bat >/dev/null 2>&1; then
            self | LESS='' bat --paging always --file-name install.sh
          else
            case "${VISUAL:-${EDITOR}}" in
              *vim*) # vim, nvim, neovim ... compatible
                self | ${VISUAL:-${EDITOR}} -c ':set syntax=bash' -R -
                ;;
              *)
                tput smcup 2>/dev/null
                clear 2>/dev/null
                self | LESS='-R' ${PAGER:-less}
                tput rmcup 2>/dev/null
                ;;
            esac
          fi
          break
          ;;
        n|no)
          break
          ;;
        c|cancel)
          printf '\n' >&2
          printf '⛔️ Installation aborted...\n' >&2 && exit 1
          ;;
      esac
    done
  ) < /dev/tty || exit 1
  printf '\n' >&2
fi

install
}
