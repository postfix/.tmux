<p align="center">
  <picture>
    <source media="(prefers-color-scheme: light)" srcset=".logo/logomark+wordmark.svg">
    <source media="(prefers-color-scheme: dark)" srcset=".logo/logomark+wordmark.svg">
    <img alt="Oh my tmux! logo and wordmark" src=".logo/logomark+wordmark.svg">
  </picture>
</p>

˗ˏˋ ★ ˎˊ˗ My self-contained, pretty and versatile tmux configuration, made with ❤️ ˗ˏˋ ★ ˎˊ˗

**mydots**: my terminal dotfiles in one repository. The tmux configuration
(a fork of [Oh my tmux!](https://github.com/gpakosz/.tmux), described below)
plus the configs of the tools it works with, each in its own folder:

| Folder | Installed as | What |
|---|---|---|
| `.tmux.conf`, `.tmux.conf.local`, `plugins/` | `~/.tmux.conf`, `~/.tmux.conf.local`, `~/.tmux/plugins` | tmux, with tpm, tmux-continuum and tmux-cpu bundled; tmux-resurrect and tmux-assistant-resurrect cloned from the postfix forks |
| `vim/vimrc` | `~/.vimrc` | vim: syntax highlighting, Catppuccin Mocha colours, IDE comforts, no plugins |
| `w3m/config` | `~/.w3m/config` | w3m: Sixel images, `q` quits without asking |
| `glow/glow.yml` | `~/.config/glow/glow.yml` (Linux) | glow: Markdown viewer settings |
| `foot/foot.ini` | `~/.config/foot/foot.ini` (Linux) | Foot terminal: GNOME Terminal look, Sixel images |

`install.sh` installs all of them, and the tools they need (see "Installation").

<p align="center">
  <img alt="Oh my tmux! status line with the Catppuccin Mocha palette" src=".logo/screenshot.png">
</p>

Installation
------------

**Requirements:**

  - tmux **`>= 2.6`** running on Linux, macOS, FreeBSD, OpenBSD, Windows
    (WSL or Cygwin — not recommended)
  - awk, perl (optionally with Time::HiRes support for sub-second timestamps),
    grep, and sed
  - Outside of tmux, the `TERM` environment variable must be set to
    `xterm-256color` (Foot's own `TERM=foot` works too)

**What this fork adds**

  - plugins in `.tmux.conf.local`: tmux-resurrect, tmux-continuum (saves every
    15 minutes, restores when tmux starts), tmux-assistant-resurrect and
    tmux-cpu (CPU / GPU in the status line)
  - vi copy mode, mouse on, copying to the system clipboard (xsel or xclip,
    pbcopy on macOS)
  - `<prefix> ?` (or `<prefix> /`) opens a cheat sheet popup with the key bindings (`q` closes
    it); tmux's full key list stays at `<prefix> :list-keys`
  - a calm status line palette (Catppuccin Mocha tones: dark greys, blue and
    lavender accents), set by `tmux_conf_theme_colour_*` in `.tmux.conf.local`,
    with muted copy-mode selection and search highlight colours
  - true colour in 256-colour terminals (GNOME Terminal and other VTE
    terminals): without it tmux rounds colours to the 256-colour palette; a
    terminal window attached before the config loaded needs a detach and
    reattach to get it
  - `<prefix> n` / `<prefix> p` switch to the next / previous window again
    (Oh my tmux! unbinds them); paste stays on `<prefix> ]`
  - Ctrl + left click on a file or URL opens it:
      - `.md` / `.markdown` in a `glow` popup (`q` closes it)
      - `.html` / `.htm` in `w3m` with Sixel images in a new window (`q`
        closes it; tmux drops Sixel images drawn in a popup, so HTML gets a
        window)
      - any other text file (source code in any language, configs, logs,
        `Makefile`, …) in `vim` in a new window (`:q` closes it). A
        `path:line:col` from `rg`, `grep` or a compiler, such as
        `src/main.rs:42:7`, opens at that line and column. Binary files are
        skipped (checked with `file`)

    It finds plain paths such as `docs/README.md`, `http(s)://…/x.md` or
    `…/x.html` URLs and OSC 8 links (`file://` included); relative paths are
    read from the pane's current directory. A missing `.md` / `.html` file
    shows "no such file" in the status line; clicking any other word that is
    not a file does nothing. Ctrl + click is no longer passed to programs in
    the pane (for example vim); inside vim, Ctrl + click on a file name opens
    that file in another window
  - vim (`vim/vimrc`, built-in features only, no plugins): syntax highlighting
    in Catppuccin Mocha true colour (falls back to the built-in `habamax` in
    256-colour terminals), line numbers, highlighted cursor line, mouse
    (beyond column 223 too), smart indent with 4 spaces (file types such as
    Makefiles keep their own), bracket matching and `%` jumps (matchit),
    incremental search ignoring case until you type a capital (`Ctrl-L` clears
    the highlight), a status line with mode, file, type, encoding and
    line:column, visible tabs and trailing spaces, persistent undo in
    `~/.vim/undo`, and a file tree on the left with `Space e` (netrw)
  - images in panes through Sixel: tmux 3.4 and later draws Sixel images itself,
    so they stay in place when panes split or scroll; run tmux in a terminal
    with Sixel support, such as [Foot] on Wayland (`install.sh` installs a
    `foot.ini`, see below). Keep `allow-passthrough` off:
    Sixel does not need it. kitty does not support Sixel, and its own image
    protocol breaks inside tmux
  - tpm, tmux-continuum and tmux-cpu are bundled in `plugins/` (upstream
    copies). tmux-resurrect and tmux-assistant-resurrect are not: they come
    from the patched forks
    [postfix/tmux-resurrect](https://github.com/postfix/tmux-resurrect#readme)
    and
    [postfix/tmux-assistant-resurrect](https://github.com/postfix/tmux-assistant-resurrect#readme)
    (see each fork's README for what it changes), which the `@plugin` lines in
    `.tmux.conf.local` name and `install.sh` clones. The forks fix the
    plugins for tmux control-mode clients (`tmux -C`, used by litty and
    iTerm2): resurrect acts on your own terminal instead of such a client, so
    a restore no longer kills the session under your terminal, and restored
    assistants wait for a real terminal instead of treating that client as
    one. The patches live only in the forks; this repository keeps no copy

**Requirements of this fork** (`install.sh` installs them, see "Dependencies"
below)

| Tool | Debian / Ubuntu | macOS (Homebrew) | Used by | Without it |
|---|---|---|---|---|
| `git` | git | git | `curl \| bash` install (clones this repository) | use a checkout instead |
| `xsel` or `xclip` | xsel / xclip | built in (`pbcopy`) | copy to the system clipboard | copies stay inside tmux |
| `xclip` | xclip | built in (`pbcopy`) | `p` in vi copy mode (clipboard + middle-click selection) | that key fails |
| `less` | less | built in | `<prefix> ?` cheat sheet popup | popup closes at once |
| `glow` | glow | glow | Ctrl + click on a `.md` path or URL opens it in a popup | popup shows "glow: not found" |
| `w3m` | w3m | w3m | Ctrl + click on a `.html` path or URL opens it in a window | the window closes at once |
| `vim` | vim (`vim-tiny` has no syntax highlighting) | built in | Ctrl + click on a text file opens it in a window; `vim/vimrc` | the window closes at once |
| `file` | file | built in | Ctrl + click tells text files from binaries | clicks on text files do nothing |
| `img2sixel` | libsixel-bin | libsixel | images in that w3m window | no images, text only |
| `foot` | foot | none: iTerm2 3.5+ or WezTerm, by hand | terminal for Sixel images in panes (any Sixel terminal works) | no images; text works as before |
| fonts | fonts-ubuntu, fonts-noto-color-emoji, fonts-cantarell | none | the fonts in `foot.ini` (terminal, emoji, title bar) | Foot falls back to other fonts |
| `chafa` | chafa | chafa | showing an image in a pane: `chafa -f sixels photo.jpg` | use another Sixel image viewer |
| `lsof` | lsof | built in | finding the tmux binary | falls back to `/proc`, works on Linux |
| `jq`, `python3` | jq, python3 | jq, python | tmux-assistant-resurrect | assistant sessions are not saved or restored |
| `sensors` | lm-sensors | none | tmux-cpu `#{cpu_temp}` (averages the AMD `Tccd` / Intel `Core` readings) | CPU temperature is empty |
| `nvidia-smi` | NVIDIA driver, by hand | none | tmux-cpu `#{gpu_percentage}` `#{gpu_temp}` | GPU fields are empty |
| `iostat` | sysstat | built in | tmux-cpu `#{cpu_percentage}` | falls back to `sar`, then a rougher `ps` estimate |

Check what is installed:
```
$ for c in git xsel xclip less glow w3m img2sixel vim file foot chafa lsof jq python3 sensors nvidia-smi iostat; do printf '%-11s %s\n' "$c" "$(command -v "$c" || echo MISSING)"; done
```

If a bundled plugin is broken in `~/.tmux/plugins`, run `install.sh` again: it
copies the bundled version over it, unless that plugin is a git checkout (see
"Installation").

To check that images work, run this in a Foot window inside tmux. tmux reports
features per terminal window, so the list must include `sixel` (and `RGB`):
```
$ tmux display -p '#{client_termfeatures}'
$ chafa -f sixels ~/Pictures/photo.jpg
```

[Foot]: https://codeberg.org/dnkl/foot

**Dependencies**

`install.sh` installs the missing tools from the table above before it installs
the configuration (on Debian / Ubuntu `sudo` asks for your password):

  - Debian / Ubuntu: `apt-get update`, then `apt-get install` of the missing
    packages. The desktop packages (`xclip`, `xsel`, `foot` and the fonts in
    `foot.ini`: `fonts-ubuntu`, `fonts-noto-color-emoji`, `fonts-cantarell`)
    are installed only in a graphical session (`DISPLAY` or `WAYLAND_DISPLAY`
    set), so a server over SSH gets only the terminal tools.
  - macOS: Homebrew (`brew install tmux git glow w3m libsixel chafa jq
    python`); perl, less, lsof, iostat and `pbcopy` come with macOS.

It never stops because of a package: whatever it cannot install is listed at the
end under "Install by hand", for example:

  - `nvidia-smi`, which comes with the NVIDIA driver (only for the GPU fields)
  - a package your apt sources do not have, such as `glow` on older Ubuntu
    releases ([glow installation](https://github.com/charmbracelet/glow#installation))
  - the desktop packages, when run without a graphical session
  - Homebrew itself on macOS (<https://brew.sh>), then run `install.sh` again
  - on macOS, a terminal that shows Sixel images in tmux: iTerm2 3.5 or later,
    or WezTerm (`brew install --cask iterm2`)

`INSTALL_DEPS=false ./install.sh` skips this step; `DRY_RUN=true` prints the
install commands without running them.

**macOS**

The configuration works on macOS with these differences:

  - `foot.ini` is not installed (Foot is Linux only); use iTerm2 3.5+ or
    WezTerm for Sixel images
  - `glow.yml` is not installed: glow on macOS reads its config from another
    folder; the Ctrl + click popup passes the width itself
  - copying goes to the macOS clipboard through `pbcopy`, including `p` in vi
    copy mode (there is no middle-click selection)
  - tmux-cpu shows CPU usage (from the built-in `iostat`); the CPU temperature
    and GPU fields stay empty
  - Ctrl + click on HTML depends on Homebrew's `w3m` showing images with
    `-sixel`; this has not been tried on macOS, so pages may show text only

**Installation**

The installer first installs the missing dependencies (see "Dependencies"
above), then copies `.tmux.conf` and `.tmux.conf.local` into your home
directory as plain files. An existing `~/.tmux.conf`, `~/.tmux.conf.local` or
`~/.config/tmux/tmux.conf` is renamed with a timestamp first. It never moves
`~/.tmux` (where tpm keeps the plugins) and never touches a running tmux
server, so open sessions and tmux-resurrect saves are left alone. It is safe to
run from inside tmux.

From a checkout (installs that checkout; it downloads only missing packages and
the two plugin forks):
```
$ git clone --single-branch https://github.com/postfix/mydots.git ~/WorkSpace/mydots
$ ~/WorkSpace/mydots/install.sh
```

Without a checkout (clones into `~/.local/share/mydots`):
```
curl -fsSL "https://github.com/postfix/mydots/raw/refs/heads/master/install.sh#$(date +%s)" | bash
```

The installer also copies the bundled `plugins/` folder (tpm, tmux-continuum,
tmux-cpu) into `~/.tmux/plugins`, merging with any plugins already there, and
clones tmux-resurrect and tmux-assistant-resurrect from the postfix forks
(`git clone https://github.com/postfix/<name> ~/.tmux/plugins/<name>`; if that
fails, for example offline, it is listed under "Install by hand", and
`<prefix> I` in tmux installs them through tpm from the `@plugin` lines). A
plugin in `~/.tmux/plugins` that is a git checkout (it has a `.git` folder) is
never overwritten, because that would undo your own commits and edits; update
it with git (`git pull`, or `<prefix> u` in tmux). An old copied
tmux-resurrect or tmux-assistant-resurrect folder without `.git` is renamed
with a timestamp and replaced by a clone.

It also installs `vim/vimrc` as `~/.vimrc` and `w3m/config` as `~/.w3m/config`,
and on Linux `glow/glow.yml` as `~/.config/glow/glow.yml` and `foot/foot.ini` as
`~/.config/foot/foot.ini`; a different existing file is renamed with a timestamp
first, an identical one is left alone. `foot.ini` is the [Foot] terminal
config: the GNOME Terminal look (Ubuntu Mono 13 with colour emoji, its dark
palette, 8 px padding, 100x30 characters, steady block cursor, 10000 lines of
scrollback) and a title bar styled like Adwaita Dark, because GNOME has no
server-side window decorations; Foot reads it in new windows.

Then load the new configuration in a running tmux server with
`tmux source ~/.tmux.conf`, or start tmux. The plugins are already in place.

To update a bundled plugin (tpm, tmux-continuum, tmux-cpu), replace its folder
in `plugins/` with a fresh copy from its upstream repository (without the `.git`
folder), commit, and run `install.sh`. `<prefix> u` does not work on the
bundled copies because they are not git checkouts. The two fork clones update
with `git pull` or `<prefix> u`.

To update later, pull the checkout and run `install.sh` again. Your previous
`~/.tmux.conf.local` is kept as a timestamped backup, so merge any local edits
back from it, or better, commit them to this repository first.

`test-install.sh` runs the installer against a throwaway home directory and
checks the behavior above:
```
$ bash test-install.sh
```

**Trying a configuration without touching your sessions**

Open a new terminal window (not a pane inside tmux), then start a separate tmux
server with the plugins removed, so tmux-resurrect and tmux-continuum neither
restore nor save anything:
```
$ grep -v '@plugin' ~/.tmux.conf.local > ~/.cache/tmux-test.local
$ env -u TMUX TMUX_CONF=~/.tmux.conf TMUX_CONF_LOCAL=~/.cache/tmux-test.local tmux -L test new -s test
```
`-L test` gives the test server its own socket, so your normal server is not
affected. To try the checkout instead of the installed copy, use
`TMUX_CONF=~/WorkSpace/mydots/.tmux.conf` and add
`-f ~/WorkSpace/mydots/.tmux.conf` after `-L test`. Stop the test server with
`tmux -L test kill-server`.

🚨 **Put your customizations in `.tmux.conf.local`. Change the main
`.tmux.conf` only for features meant for everyone using this fork (like the
cheat sheet).**

If you're a Vim user, setting the `VISUAL` or `EDITOR` environment variable to
`vim` will enable and further customize the `vi-style` key bindings (see tmux
manual).

If you're new to tmux, I recommend reading the [tmux getting started
guide][getting-started], as well as the [tmux 3: Productive Mouse-Free
Development][bhtmux3] book by [@bphogan].

Now proceed to [adjust] your `.local` customization file copy.

[getting-started]: https://github.com/tmux/tmux/wiki/Getting-Started
[bhtmux3]: https://pragprog.com/titles/bhtmux3/tmux-3/
[@bphogan]: https://bphogan.com/
[adjust]: #configuration

Troubleshooting
---------------

  - **I believe something's not quite right**

    Please make sure no tmux client or server process is currently running.

    Then launch tmux with:
    ```
    $ tmux -f /dev/null -L test
    ```

    Which launches a new tmux client/server pair without loading any
    configuration.

    If the issue is still reproducing, please reach out to the tmux project for
    support.

    Otherwise, please open an issue describing what doesn't work and I'll do my
    best to address it.

  - **I tried to use `set`, `bind` and `unbind` in my `.local` customization
    file, but Oh my tmux! overwrites my preferences**

    When that happens append `#!important` to the line:

    ```
    bind c new-window -c '#{pane_current_path}' #!important
    ```

    ```
    set -g default-terminal "screen-256color" #!important
    ```

  - **Status line is broken and/or gets duplicated at the bottom of the screen**

    This could happen on Linux when the distribution provides a version of glib
    that received Unicode 9.0 upgrades (glib `>= 2.50.1`) while providing a
    version of glibc that didn't (glibc `< 2.26`). Typically VTE-based terminal
    emulators rely on glib's `g_unichar_iswide()` function while tmux relies on
    glibc's `wcwidth()` function. When these two functions disagree, display
    gets messed up. You may also configure `LC_CTYPE` to use a `UTF-8` locale.

    This can also happen on macOS when using iTerm2 and "Use Unicode version 9
    character widths" is enabled in `Preferences... > Profiles > Text`.

    For that reason, the sample `.local` customization file stopped using
    Unicode characters for which width changed between Unicode 8.0 and 9.0
    standards, as well as emojis.

  - **I installed Powerline and/or (patched) fonts but I can't see the Powerline
    symbols**

    **🤯 Please realize that you don't need to install [Powerline].**

    You only need fonts patched with Powerline symbols or the standalone
    `PowerlineSymbols.otf` font.

    Then make sure your `.local` customization file copy uses the [Powerline
    code points] for the
    `tmux_conf_theme_left_separator_main`,
    `tmux_conf_theme_left_separator_sub`,
    `tmux_conf_theme_right_separator_main`
    and `tmux_conf_theme_right_separator_sub` variables.

[Powerline]: https://github.com/Lokaltog/powerline
[Powerline code points]: #enabling-the-powerline-look

Features
--------

  - `C-a` acts as secondary prefix, while keeping default `C-b` prefix
  - Visual theme inspired by [Powerline][]
  - [Maximize any pane to a new window with `<prefix> +`][maximize-pane]
  - Mouse mode toggle with `<prefix> m`
  - Laptop battery status line information
  - Uptime status line information
  - Optional highlight of focused pane
  - Configurable new sessions, windows and panes behavior (to optionally retain
    the current path)
  - SSH/Mosh aware username and hostname status line information
  - SSH/Mosh aware pane splitting (with automatic reconnection to the remote
    server)
  - Copy to OS clipboard (needs `xsel`, `xclip`, or `wl-copy` on Linux)
  - Support for `\uXXXX` (BMP) and `\UXXXXXXXX` (supplementary plane) Unicode
    escapes
  - [PathPicker][] integration, if available
  - [Urlscan][] (preferred) or [Urlview][] integration, if available

[maximize-pane]: http://pempek.net/articles/2013/04/14/maximizing-tmux-pane-new-window/
[PathPicker]: https://facebook.github.io/PathPicker/
[Urlview]: https://packages.debian.org/stable/misc/urlview
[Urlscan]: https://github.com/firecat53/urlscan

The "Maximize any pane to a new window with `<prefix> +`" feature is different
from the builtin `resize-pane -Z` command, as it allows you to further split a
maximized pane. It's also more flexible by allowing you to maximize a pane to a
new window, then change window, then go back and the pane is still in maximized
state in its own window. You can then minimize a pane by using `<prefix> +`
either from the source window or the maximized window.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: light)" srcset="https://cloud.githubusercontent.com/assets/553208/9890858/ee3c0ca6-5c02-11e5-890e-05d825a46c92.gif">
    <source media="(prefers-color-scheme: dark)" srcset="https://cloud.githubusercontent.com/assets/553208/9890858/ee3c0ca6-5c02-11e5-890e-05d825a46c92.gif">
    <img alt="Maximizing a pane" src="https://cloud.githubusercontent.com/assets/553208/9890858/ee3c0ca6-5c02-11e5-890e-05d825a46c92.gif">
  </picture>
</p>

Mouse mode allows you to set the active window, set the active pane, and resize
panes. It also switches automatically to copy-mode when you select text.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: light)" srcset="https://cloud.githubusercontent.com/assets/553208/9890797/8dffe542-5c02-11e5-9c06-a25b452e6fcc.gif">
    <source media="(prefers-color-scheme: dark)" srcset="https://cloud.githubusercontent.com/assets/553208/9890797/8dffe542-5c02-11e5-9c06-a25b452e6fcc.gif">
    <img alt="Mouse mode" src="https://cloud.githubusercontent.com/assets/553208/9890797/8dffe542-5c02-11e5-9c06-a25b452e6fcc.gif">
  </picture>
</p>

Bindings
--------

tmux may be controlled from an attached client by using a key combination of a
prefix key, followed by a command key. This configuration uses `C-a` as a
secondary prefix while keeping `C-b` as the default prefix. In the following
list of key bindings:
  - `<prefix>` means you have to either hit <kbd>Ctrl</kbd> + <kbd>a</kbd> or <kbd>Ctrl</kbd> + <kbd>b</kbd>
  - `<prefix> c` means you have to hit <kbd>Ctrl</kbd> + <kbd>a</kbd> or <kbd>Ctrl</kbd> + <kbd>b</kbd> followed by <kbd>c</kbd>
  - `<prefix> C-c` means you have to hit <kbd>Ctrl</kbd> + <kbd>a</kbd> or <kbd>Ctrl</kbd> + <kbd>b</kbd> followed by <kbd>Ctrl</kbd> + <kbd>c</kbd>

This configuration uses the following bindings:

  - `<prefix> e` opens the `.local` customization file copy with the editor
    defined by the `VISUAL` or `EDITOR` environment variable (defaults to `vim`
    when empty)
  - `<prefix> r` reloads the configuration
  - `C-l` clears both the screen **and** the tmux history

  - `<prefix> C-c` creates a new session
  - `<prefix> C-f` lets you switch to another session by name
  - `<prefix> BTab` brings you to the last active session

  - `<prefix> C-h` and `<prefix> C-l` let you navigate windows left/right
    (default `<prefix> n` is unbound and `<prefix> p` is repurposed)
  - `<prefix> C-S-H` and `<prefix> C-S-L` let you swap windows left/right
    (requires `extended-keys` support)
  - `<prefix> Tab` brings you to the last active window

  - `<prefix> -` splits the current pane vertically
  - `<prefix> _` splits the current pane horizontally
  - `<prefix> h`, `<prefix> j`, `<prefix> k` and `<prefix> l` let you navigate
    panes à la Vim
  - `<prefix> H`, `<prefix> J`, `<prefix> K`, `<prefix> L` let you resize panes
  - `<prefix> <` and `<prefix> >` let you swap panes
  - `<prefix> +` maximizes the current pane to a new window

  - `<prefix> m` toggles mouse mode on or off

  - `<prefix> U` launches Urlscan (preferred) or Urlview, if available
  - `<prefix> F` launches Facebook PathPicker, if available

  - `<prefix> Enter` enters copy-mode
  - `<prefix> b` lists the paste-buffers
  - `<prefix> p` pastes from the top paste-buffer
  - `<prefix> P` lets you choose the paste-buffer to paste from

Additionally, `copy-mode-vi` matches [my own Vim configuration].

[my own Vim configuration]: https://github.com/gpakosz/.vim.git

Bindings for `copy-mode-vi`:

  - `v` begins selection / visual mode
  - `C-v` toggles between blockwise visual mode and visual mode
  - `H` jumps to the start of the line
  - `L` jumps to the end of the line
  - `y` copies the selection to the top paste-buffer
  - `Escape` cancels the current operation

It's also possible to preserve the tmux stock bindings by setting the
`tmux_conf_preserve_stock_bindings` variable to `true` in your `.local`
customization file copy.

Configuration
-------------

While this configuration tries to bring sane default settings, you may want to
customize it further to your needs.

🚨 Again, you should never alter the main `.tmux.conf` or `tmux.conf` file.
If you do, you're on your own.

Please refer to the sample `.local` customization file to know more about the
variables that allow you to alter different behaviors. Upon successful
installation, pressing `<prefix> e` will open your `.local` customization file
copy with the editor defined by the `VISUAL` or `EDITOR` environment variable
(defaults to `vim` when empty).

### Enabling the Powerline look

Powerline originated as a status-line plugin for Vim. Its popular eye-catching
look is based on the use of special symbols:

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: light)" srcset="https://github.com/user-attachments/assets/55afd317-150b-42f0-9ef3-fa619be7b160">
    <source media="(prefers-color-scheme: dark)" srcset="https://github.com/user-attachments/assets/55afd317-150b-42f0-9ef3-fa619be7b160">
    <img alt="Powerline symbols" src="https://github.com/user-attachments/assets/55afd317-150b-42f0-9ef3-fa619be7b160">
  </picture>
</p>

To make use of these symbols, there are several options:

  - Use a font that already bundles those: this is the case for the [Source Code
    Pro][source code pro] font
  - Use a [pre-patched font][powerline patched fonts]
  - Use your preferred font along with the standalone [Powerline font][powerline
    font] (that only contains the Powerline symbols): [this highly depends on
    your operating system and your terminal emulator][terminal support], for
    instance here's a screenshot of iTerm2 configured to use
    `PowerlineSymbols.otf` for non-ASCII symbols:
    <p align="center">
      <picture>
        <source media="(prefers-color-scheme: light)" srcset="https://user-images.githubusercontent.com/553208/62243890-8232f500-b3de-11e9-9b8c-51a5d38bdaa8.png">
        <source media="(prefers-color-scheme: dark)" srcset="https://user-images.githubusercontent.com/553208/62243890-8232f500-b3de-11e9-9b8c-51a5d38bdaa8.png">
        <img alt="iTerm2 + Powerline font" src="https://user-images.githubusercontent.com/553208/62243890-8232f500-b3de-11e9-9b8c-51a5d38bdaa8.png">
      </picture>
    </p>

[source code pro]: https://github.com/adobe-fonts/source-code-pro/releases/latest
[powerline patched fonts]: https://github.com/powerline/fonts
[powerline font]: https://github.com/powerline/powerline/raw/develop/font/PowerlineSymbols.otf
[terminal support]: http://powerline.readthedocs.io/en/master/usage.html#usage-terminal-emulators

Then edit your `.local` customization file copy (with `<prefix> e`) and adjust
the following variables:

```
tmux_conf_theme_left_separator_main='\uE0B0'
tmux_conf_theme_left_separator_sub='\uE0B1'
tmux_conf_theme_right_separator_main='\uE0B2'
tmux_conf_theme_right_separator_sub='\uE0B3'
```

The [Powerline manual] contains further details on how to install fonts
containing the Powerline symbols.

[Powerline manual]: http://powerline.readthedocs.org/en/latest/installation.html#fonts-installation

### Configuring the status line

Edit your `.local` customization file copy (`<prefix> e`) and adjust the
`tmux_conf_theme_status_left` and `tmux_conf_theme_status_right` variables to
your liking.

This configuration supports the following builtin variables:

  - `#{battery_bar}`: horizontal battery charge bar
  - `#{battery_hbar}`: 1 character wide, horizontal battery charge bar
  - `#{battery_vbar}`: 1 character wide, vertical battery charge bar
  - `#{battery_percentage}`: battery percentage
  - `#{battery_status}`: is battery charging or discharging?
  - `#{circled_window_index}`: circled window number (from ⓪ to ⑳)
  - `#{circled_session_name}`: circled session number (from ⓪ to ⑳)
  - `#{hostname}`: SSH/Mosh aware hostname information
  - `#{hostname_full}`: SSH/Mosh aware fully qualified hostname
  - `#{hostname_ssh}`: SSH/Mosh aware hostname information, blank when not
    connected to a remote server through SSH/Mosh
  - `#{hostname_full_ssh}`: SSH/Mosh aware fully qualified hostname, blank when
    not connected to a remote server through SSH/Mosh
  - `#{loadavg}`: load average
  - `#{mouse}`: is mouse mode enabled?
  - `#{pairing}`: is the current session attached to more than one client?
  - `#{pretty_pane_current_path}`: prettified `#{pane_current_path}` when its
    length is too long
  - `#{prefix}`: is prefix being pressed?
  - `#{root}`: is the current user root?
  - `#{synchronized}`: are the panes synchronized?
  - `#{uptime_y}`: uptime years
  - `#{uptime_d}`: uptime days, modulo 365 when `#{uptime_y}` is used
  - `#{uptime_h}`: uptime hours
  - `#{uptime_m}`: uptime minutes
  - `#{uptime_s}`: uptime seconds
  - `#{username}`: SSH/Mosh aware username information
  - `#{username_ssh}`: SSH/Mosh aware username information, blank when not
    connected to a remote server through SSH/Mosh

Besides the variables mentioned above, the `tmux_conf_theme_status_left` and
`tmux_conf_theme_status_right` variables support the usual tmux syntax, e.g.
using `#()` to call an external command that inserts weather information
provided by [wttr.in]:
```
tmux_conf_theme_status_right='#{prefix}#{pairing}#{synchronized} #(curl -m 1 wttr.in?format=3 2>/dev/null; sleep 900) , %R , %d %b | #{username}#{root} | #{hostname} '
```
The `sleep 900` call makes sure the network request is issued at most every 15
minutes regardless of the value of `status-interval`.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: light)" srcset="https://user-images.githubusercontent.com/553208/52175490-07797c00-27a5-11e9-9fb6-42eec4fe4188.png">
    <source media="(prefers-color-scheme: dark)" srcset="https://user-images.githubusercontent.com/553208/52175490-07797c00-27a5-11e9-9fb6-42eec4fe4188.png">
    <img alt="Weather information from wttr.in" src="https://user-images.githubusercontent.com/553208/52175490-07797c00-27a5-11e9-9fb6-42eec4fe4188.png">
  </picture>
</p>

[wttr.in]: https://github.com/chubin/wttr.in#one-line-output

💡 You can also define your own custom variables by defining your own POSIX
shell functions, see the sample `.local` customization file for instructions.

Finally, remember that `tmux_conf_theme_status_left` and
`tmux_conf_theme_status_right` end up being given to tmux as `status-left` and
`status-right` which means they're passed through `strftime()`. As such, the `%`
character has a special meaning and needs to be escaped by doubling it, e.g.
```
tmux_conf_theme_status_right='#(echo foo %% bar)'
```
See also `man 3 strftime`.

### Using TPM plugins

This configuration comes with built-in [TPM] support:

  - Use the `set -g @plugin ...` syntax to enable a plugin
  - Whenever a plugin introduces a variable to be used in `status-left` or
    `status-right`, you can use it in the `tmux_conf_theme_status_left` and
    `tmux_conf_theme_status_right` variables, see instructions above 👆
  - ⚠️ Do not add `set -g @plugin 'tmux-plugins/tpm'` to any configuration file
  - ⛔️ Do not add `run '~/.tmux/plugins/tpm/tpm'` to any configuration file

⚠️ The TPM bindings differ slightly from upstream:
  - Installing plugins: `<prefix> I`
  - Uninstalling plugins: `<prefix> M-u`
  - Updating plugins: `<prefix> u`

See the sample `.local` customization file for further instructions.

[TPM]: https://github.com/tmux-plugins/tpm

### Using Oh my tmux! on Windows

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: light)" srcset="https://github.com/user-attachments/assets/7f84a687-fb4d-4817-a445-419e63ccfac5">
    <source media="(prefers-color-scheme: dark)" srcset="https://github.com/user-attachments/assets/7f84a687-fb4d-4817-a445-419e63ccfac5">
    <img alt="Windows Terminal + WSL" src="https://github.com/user-attachments/assets/7f84a687-fb4d-4817-a445-419e63ccfac5">
  </picture>
</p>

⚠️ I don't recommend running this configuration with [Cygwin] anymore. Forking
under Cygwin is extremely slow and this configuration issues a fair amount of
`run-shell` commands under the hood. As such, you will experience high CPU
usage.

Instead, I recommend [Windows Subsystem for Linux][WSL] along with [Windows
Terminal]. As an alternative, you may also consider using [Mintty as a terminal
for WSL][wsltty].

[Cygwin]: https://www.cygwin.com
[WSL]: https://learn.microsoft.com/en-us/windows/wsl
[wsltty]: https://github.com/mintty/wsltty
[Windows Terminal]: https://aka.ms/terminal
