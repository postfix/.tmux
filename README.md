# mydots

Dotfiles for tmux, Vim, Foot, Glow, w3m, brow6el, lf, and NeoMutt (Gmail), with tmux plugins for session
restore and system stats. Inside tmux, Ctrl-click opens Markdown in Glow,
HTML in brow6el (or w3m), and source files in Vim. `<prefix> f` or Ctrl-right-click opens
the lf file manager in a popup.

## Install

Run as your regular user. Use tmux 3.5 or newer for the workflow described below.

```sh
git clone https://github.com/postfix/mydots.git ~/mydots
cd ~/mydots
bash install.sh
```

Start tmux or reload a running server with `tmux source-file ~/.tmux.conf`.
The installer itself leaves running sessions alone.

The installer uses apt on Debian and Ubuntu and Homebrew on macOS. It reports
packages it could not install under **Install by hand**. On other systems, use
your package manager. The script requires Bash and checks for `tmux`, `git`,
`perl`, `sed`, and `awk`.

| Feature | Tools |
| --- | --- |
| Cheat sheet and file opening | `less`, `glow`, `w3m`, `vim`, `file` |
| Mail | `neomutt`, `secret-tool` (Debian `libsecret-tools`) for the Gmail app password |
| File manager | `lf` (apt in Debian 13 and newer; otherwise see [lf installation](https://github.com/gokcehan/lf#installation)) |
| Clipboard | `xsel` or `xclip` on X11, `wl-copy` on Wayland when available, `pbcopy` on macOS |
| brow6el (Linux) | `bubblewrap`; to build: the `-dev` packages `brow6el-update` lists, `cmake`, `jq` |
| Inline images | A Sixel-capable terminal, `img2sixel` (Debian `libsixel-bin`, Homebrew `libsixel`), and `chafa` for testing |
| Foot fonts | Ubuntu Mono, Noto Color Emoji, and Cantarell |
| Assistant session restore | `jq`, `python3` |
| System stats | `iostat` (Debian `sysstat`), `sensors` (Debian `lm-sensors`), `nvidia-smi` from the NVIDIA driver |
| tmux binary discovery | `lsof`, with a Linux `/proc` fallback |

On Debian and Ubuntu, the installer adds Foot, its fonts, `xsel`, and `xclip`
only when `DISPLAY` or `WAYLAND_DISPLAY` is set. It installs the Foot and Glow
configs on Linux, including over SSH.

Use `DRY_RUN=true bash install.sh` to preview the install or
`INSTALL_DEPS=false bash install.sh` to skip package installation.

## Installed files

| In this repository | Installed at |
| --- | --- |
| [`.tmux.conf`](.tmux.conf), [`.tmux.conf.local`](.tmux.conf.local) | `~/.tmux.conf`, `~/.tmux.conf.local` |
| [`vim/vimrc`](vim/vimrc) | `~/.vimrc` |
| [`foot/foot.ini`](foot/foot.ini) | `$XDG_CONFIG_HOME/foot/foot.ini` on Linux |
| [`glow/glow.yml`](glow/glow.yml) | `$XDG_CONFIG_HOME/glow/glow.yml` on Linux |
| [`w3m/config`](w3m/config) | `~/.w3m/config` |
| [`lf/lfrc`](lf/lfrc) | `$XDG_CONFIG_HOME/lf/lfrc` |
| [`neomutt/neomuttrc`](neomutt/neomuttrc), [`neomutt/gmail.muttrc`](neomutt/gmail.muttrc), [`neomutt/mailcap`](neomutt/mailcap) | `$XDG_CONFIG_HOME/neomutt/` |
| [`neomutt/account.muttrc.example`](neomutt/account.muttrc.example) | `$XDG_CONFIG_HOME/neomutt/accounts/1.muttrc`, only when missing; never overwritten |
| [`brow6el/brow6el`](brow6el/brow6el), [`brow6el/brow6el-update`](brow6el/brow6el-update) | `~/.local/bin/` on Linux |
| [`brow6el/brow6el-update.service`](brow6el/brow6el-update.service), [`.timer`](brow6el/brow6el-update.timer) | `$XDG_CONFIG_HOME/systemd/user/`, timer enabled, on Linux |
| [`plugins/`](plugins/) | `~/.tmux/plugins/` |

`XDG_CONFIG_HOME` defaults to `~/.config`. Existing regular tmux configs,
including the XDG copies, get timestamped backups. The installer removes tmux
config symlinks and leaves their targets in place. Other configs get a backup
when their contents differ.

## tmux

Use `Ctrl-b` or `Ctrl-a` as the prefix. The Catppuccin Mocha status line shows
the current session, windows, CPU and GPU stats, and battery when available.
Mouse support and vi copy mode are enabled.

![mydots tmux status line with the Catppuccin Mocha palette](.logo/screenshot.png)

| Keys after the prefix | Action |
| --- | --- |
| `?` or `/` | Open the cheat sheet. Press `q` to close it. In a brow6el window it lists the brow6el keys. |
| `n` / `p` | Next / previous window |
| `-` / `_` | Split top/bottom or left/right |
| `h`, `j`, `k`, `l` | Move between panes |
| `Enter` / `]` | Enter copy mode / paste the latest tmux buffer |
| `e` / `r` | Edit `~/.tmux.conf.local` / reload the configuration |

Ctrl-click resolves relative paths from the pane's working directory and,
when the path is not there, from the root of its git repository, so a path
such as `doc/report.md` in an agent's message opens from any subdirectory.
Clicking a directory opens it in lf. It recognizes plain paths, supported Markdown and HTML URLs, and OSC 8 hyperlinks.
For search or compiler output such as `src/main.rs:42:7`, Vim jumps to the
specified line and column.

When [litty](https://github.com/postfix/litty) is installed, tmux reads its
rules from `~/.config/litty/litty.tmux` and runs
`~/.local/bin/litty status` for the status bar. A window marked for attention
shows `⚑`. The `⚇` mark indicates multiple attached clients and excludes
litty's control-mode client.

## Vim, Foot, Glow, w3m, brow6el, and lf

- **Vim** uses built-in features for syntax highlighting, line numbers, smart
  indentation, and persistent undo in `~/.vim/undo`. It uses Catppuccin Mocha
  with true colour and `habamax` otherwise. Press `Space e` for the file tree or
  `Ctrl-l` to clear search highlights.
- **Foot** uses Ubuntu Mono, the GNOME Terminal dark palette, and 10,000 lines
  of scrollback. Open a new Foot window after changing the config.
- **Glow** wraps Markdown at 80 columns when run directly on Linux. The tmux
  popup wraps at its own width. Press `q` to close it.
- **w3m** opens HTML in a separate tmux window and shows inline Sixel images
  when the terminal supports them (Foot does; GNOME Terminal gets text only).
  Click a link to put the cursor on it and click again to follow it;
  right-click opens the menu (Back is there) and the wheel scrolls. Press `q`
  to quit without a prompt.
- **brow6el** is a Chromium (CEF) browser that draws pages with Sixel. On a
  Sixel terminal, Ctrl-click opens HTML in it, in a new tmux window; elsewhere
  w3m stays. Press `x` to quit and `<prefix> ?` for its keys. Install it
  once with `brow6el-update` (on Debian it first lists the `-dev` packages to
  install); the weekly `brow6el-update.timer` (`journalctl --user -u
  brow6el-update`) keeps it current. brow6el bundles its own Chromium (CEF),
  not the system Chrome, so the update script updates both. It builds the
  newest brow6el release tag on the newest stable CEF from
  cef-builds.spotifycdn.com (SHA-1 checked). When that build fails, it uses
  the newest CEF of the Chromium major the tag pins (`BROW6EL_CEF=pinned`
  always does). It switches to a build only after the build starts, and keeps
  the previous one in `~/.local/share/brow6el/builds`.
- **brow6el sandbox.** brow6el turns Chromium's own sandbox off, so the
  `brow6el` wrapper runs it in bubblewrap. It sees `/usr` and `/etc`
  read-only, the current folder and the folders of file arguments read-only,
  the network (`BROW6EL_NET=0` cuts it), and its own home
  `~/.local/share/brow6el/home` (settings in `~/.brow6el`, downloads). It
  never sees your home folder, X11, Wayland, D-Bus, or other processes.
  Started from `~` or `/`, it does not share that folder. A path argument
  opens as a `file://` URL: `brow6el docs/index.html`. In a terminal without
  Sixel or Kitty graphics (asked the way brow6el asks, through the terminal's
  Device Attributes), or before the first build, `brow6el` opens w3m instead;
  `BROW6EL_FORCE=1` skips the check. `bash test-brow6el.sh` tests it.
- **lf** shows one column of files. Left-click selects, right-click enters a
  folder or opens a file in `$EDITOR`, and middle-click or `Backspace` goes up.
  Press `q` to close the popup.

To check inline images, run these commands inside tmux in a Sixel-capable
terminal such as Foot. Look for `sixel` in the first command's output.

```sh
tmux display-message -p '#{client_termfeatures}'
chafa -f sixels photo.jpg
```

## NeoMutt and Gmail

NeoMutt reads Gmail over IMAP and sends through Gmail's SMTP server, for one
or more Google accounts. Each account is a file in `~/.config/neomutt/accounts/`
holding its address, name, and password command; these files are not in this
repository. The installer creates `1.muttrc`, the account NeoMutt opens with,
once from the example and never overwrites it.

`bash install.sh` installs NeoMutt, `secret-tool`, and these files. To install
only the mail part, leaving the tmux configs alone:

```sh
sudo apt-get install neomutt libsecret-tools   # macOS: brew install neomutt
mkdir -p ~/.config/neomutt/accounts
cp neomutt/neomuttrc neomutt/gmail.muttrc neomutt/mailcap ~/.config/neomutt/
cp -n neomutt/account.muttrc.example ~/.config/neomutt/accounts/1.muttrc
```

Then set up each account:

1. Turn on 2-Step Verification for the Google account, then create an app
   password at <https://myaccount.google.com/apppasswords>. Gmail refuses the
   normal account password from mail programs.
2. Store the app password in the GNOME keyring (it prompts for it; the 16
   letters, with or without the spaces Google shows):

   ```sh
   secret-tool store --label='NeoMutt Gmail' service neomutt user you@gmail.com
   ```

3. In `~/.config/neomutt/accounts/1.muttrc`, replace `you@gmail.com`
   everywhere and `Your Name`. On macOS, use the Keychain lines in that file
   instead.
4. For a second account, copy `1.muttrc` to `2.muttrc` and repeat steps 1–3
   with that account's address; up to five accounts, `1.muttrc` to `5.muttrc`.
5. Run `neomutt`. `g1` to `g5` switch account; mail you write or reply to is
   then sent from that account, and the status line shows which one is open.

| Key | Action |
| --- | --- |
| `j` / `k`, `gg` / `G`, `Ctrl-d` / `Ctrl-u` | Move, first / last, half page |
| `Enter`, `i` or `q` | Read a message, back to the list |
| `g1` … `g5` | Switch to account 1 … 5 and open its Inbox |
| `gi`, `gs`, `gt`, `gd`, `ga` | Inbox, Starred, Sent, Drafts, All Mail |
| `m`, `r`, `R`, `f` | Write, reply, reply to all, forward (in Vim or `$EDITOR`) |
| `e`, `d` | Archive (leaves the Inbox, stays in All Mail), move to Trash |
| `v`, then `Enter` | Attachments; HTML opens in w3m with the mouse, files in the desktop viewer |
| `B`, `Ctrl-j` / `Ctrl-k`, `Ctrl-o` | Show or hide the folder sidebar, move in it, open the folder |
| `Space` | Fold or unfold a thread |

If NeoMutt cannot log in:

- `secret-tool lookup service neomutt user you@gmail.com` must print the
  16-letter app password (spaces do not matter). If it prints nothing or
  fewer letters, store it again (step 2), with the address exactly as in the
  account file.
- A Google Workspace (company) account can have app passwords turned off by
  its administrator; the app-password page then says so.
- `g3` doing nothing means `~/.config/neomutt/accounts/3.muttrc` does not exist.

The index marks new mail with `N`, starred mail with `!`, and attachments with
`+`. HTML-only mail is shown as text through w3m, with numbered links. Colours
follow the tmux and Vim palette in any 256-colour terminal. Headers and bodies
are cached in `~/.cache/neomutt`, so reopening a folder is quick.

## Plugins and session restore

- [TPM](plugins/tpm/README.md) manages plugins. Use prefix then `I` to install
  and prefix then `u` to update Git checkouts.
- [tmux-continuum](plugins/tmux-continuum/README.md) saves every 15 minutes and
  restores on server start. Prefix then `Ctrl-s` saves manually and prefix then
  `Ctrl-r` restores with [tmux-resurrect](https://github.com/postfix/tmux-resurrect).
- [tmux-assistant-resurrect](https://github.com/postfix/tmux-assistant-resurrect)
  extends session restore to assistant sessions.
- [tmux-cpu](plugins/tmux-cpu/README.md) supplies the CPU and GPU status fields.

The installer copies bundled TPM, tmux-continuum, and tmux-cpu. It clones the
two resurrect plugins from the postfix forks, which handle tmux control-mode
clients used by litty and iTerm2. Existing plugin Git checkouts keep their
current remotes and contents. Old non-Git copies of either resurrect plugin
are backed up before cloning. Bundled plugin updates come from rerunning the
installer with an updated mydots checkout.

## Customize and update

Edit `.tmux.conf.local` for key bindings, colours, status fields, and plugins.
If the base config overrides a custom `set`, `bind`, or `unbind`, append
`#!important` to that line. Edit the other tools in their own files.

To update, pull the latest changes in your checkout and run `bash install.sh`
again. Keep lasting customizations in your checkout or merge them back from
the timestamped backups after reinstalling.

Run `bash test-install.sh` to check installation with disposable home
directories, stubbed package managers, and local plugin repositories.

The tmux configuration builds on [Oh my tmux!](https://github.com/gpakosz/.tmux).
See the [MIT](LICENSE.MIT) and [WTFPL v2](LICENSE.WTFPLv2) licenses.
