# Lightweight macOS bootstrap

This `~/.config` repository ports the keyboard-first tools and daily workflows
from [Linux dotfiles](https://github.com/eqan/linux-dotfiles) to macOS while
keeping the existing macOS window managers and hotkey tools.

Neovim and Glide were copied from Linux dotfiles at
[commit `13d4558`](https://github.com/eqan/linux-dotfiles/commit/13d45583c50936ecc01278af8395c1c6626f668a).
The Neovim config has small macOS launch/viewer branches; the Glide config is
the upstream version.

## Desktop showcase

![macOS desktop with tiled WezTerm windows](assets/macos-showcase.jpg)

## Current programs

| Role | Program |
| --- | --- |
| Package manager | Homebrew |
| Tiling window manager | Aerospace, with existing Yabai/SKHD configs preserved |
| Terminal | WezTerm + zsh (`Option+X`, `Option+Return`, or `Ctrl+Shift+N` opens a new window) |
| Keyboard | Karabiner-Elements: tap Caps Lock for Escape, hold it as Option |
| Focus border | JankyBorders, using the Linux Gruvbox focus and inactive colors |
| Editor | Neovim |
| Launcher / search | Built-in macOS Spotlight |
| Clipboard history | Maccy (`Ctrl+J` / `Ctrl+K` moves through history) |
| Screenshots | Shottr |
| Browser | Glide Browser |
| PDF viewer | Skim |
| Media / documents | VLC, Poppler, Lowdown, Groff, Tectonic, Ghostscript, Docxy, `compress`, `mdslides` |
| Mermaid PDF rendering | Google Chrome, Node.js, Mermaid CLI on first use |
| File manager | `lf`, with Yazi available |
| Shell workflow | Existing Oh My Zsh setup plus vi mode, autosuggestions, syntax highlighting, fzf, zoxide, Linux aliases, and named directory shortcuts |

## Installation

From this repository:

```sh
./install.sh
```

The installer:

- Installs Homebrew if it is missing
- Runs `brew bundle --no-upgrade` against `programs/Brewfile`
- Installs or updates the OpenAI Codex CLI when `npm` is available
- Starts a background sync at login and hourly for shared Neovim, Glide, and
  NeoMutt theme files from the Linux dotfiles `main` branch; keeps the small
  macOS PDF/browser adapter for Neovim and preserves Glide's generated types
- Keeps the repo as `~/.config`; zsh sets `XDG_CONFIG_HOME` to this path, and
  WezTerm, NeoMutt, and `mbsync` read their native configs directly from there
- Symlinks entry points and LaunchAgents that macOS expects outside `~/.config`, including zsh, SKHD, the Gmail sync agent, and document helpers; removes the old static Caps Lock/Escape `hidutil` remap for Karabiner-Elements
- Maps `Command+J/K` and `Command+U/D` to scrollback in WezTerm and Apple Terminal; WezTerm's `J/K` moves three lines per press
- Starts interactive Codex CLI sessions inline so native terminal scrollback keys can reach conversation history
- Backs up existing files before replacing them
- Applies conservative macOS defaults for Finder, Dock, keyboard repeat, and
  screenshots
- Hides Desktop icons while leaving files available in Finder's Desktop folder

Choose Glide under **System Settings -> Desktop & Dock -> Default web browser**
to make it the browser for links opened outside Glide.

Codex CLI and Claude Code both start their prompt editors in Vim mode. The
Codex's `codex` shell alias also starts with unrestricted local access and no
approval prompts; the bootstrap writes those defaults to the existing
`~/.codex/config.toml` without replacing the rest of that file. Claude Code
reads its user settings from `claude/settings.json`, linked by the bootstrap, and starts in
`bypassPermissions` mode. Claude's `Ctrl+O` copies the latest response, as in
the Linux setup. These full-access defaults remove the agents' normal command
and filesystem sandbox protections; use them only in projects you trust.

NeoMutt uses the Gmail account in `neomutt/neomuttrc`. After creating a Gmail
app password for this Mac, copy it and run
`pbpaste | ~/.config/programs/store-neomutt-gmail-password` in Terminal. The
helper stores it in the macOS login Keychain and clears the system clipboard;
then start NeoMutt with `neomutt`. Keep the Linux app password unchanged.
The Linux NeoMutt guide documents the mail workflow and helper programs, but the
Linux account `muttrc` is generated locally by Mutt Wizard and is not tracked in
that repository. This Mac uses the documented workflow with native NeoMutt
settings in `.config/neomutt` and the Vim-style bindings and theme in
`.config/mutt`. The Linux guide also describes a custom live contact-suggestion
popup and address indexer, but their implementation and local contact data are
not in the repository, so that feature is not included in this Mac port. The
threaded index sorts recently active conversations and
their newest replies first; `gg` jumps to the first (newest) entry and `G` to
the last entry. `Enter` opens the conversation viewer, `F4` opens the regular
pager, and `F7` opens the Linux-style thread viewer. `j`/`k` move through
messages there. `F6` copies a message and `Esc` then `F6` copies the thread.
`Ctrl-B` or `F8` enters link mode. `F9` translates the message through Google
Translate, so use it only for text you are comfortable sending to Google. On
compose, `a` opens `lf` to attach files; in `lf`, `P` creates a PDF copy
without page annotations.

`launchd` runs pull-only `mbsync` every five minutes and keeps a local Maildir
under `~/.local/share/mail/eqan.ahmad123@gmail.com`. The initial sync runs in
the background: new Inbox mail first, then other new mail, then older mail.
Press `o` or `O` in NeoMutt to start that same priority sync. All folders and
labels Gmail exposes over IMAP, including All Mail, Important, and Starred,
sync locally. Gmail's
All Mail repeats messages already in Inbox and Sent, so those local copies are
intentional; All Mail keeps the full archive available. Sync only pulls from
Gmail and never uploads local changes. NeoMutt checks the local mailbox every
10 seconds while open.

Karabiner-Elements needs its background service and input permissions enabled
in **System Settings -> General -> Login Items & Extensions** and **Privacy &
Security -> Input Monitoring**. The bootstrap enables “Caps Lock: tap for
Escape, hold as Option” in the Default profile; its source is
`karabiner/assets/complex_modifications/caps_lock_option_escape.json`.

In `lf`, press `e` to edit any selected file in Neovim. Opening a text file with
`l`, `Right`, or `Enter` also starts Neovim in the active terminal. Images and
videos open with their macOS default apps (Preview and QuickTime by default).
Entries are sorted by modification time with the newest first, and `lf` watches
the current directory and polls for external changes so the order refreshes.
The preview pane renders images and video thumbnails with Chafa, extracts
searchable PDF text and falls back to a page image for scanned PDFs, and reads
Word text with macOS `textutil`. WezTerm uses Sixel graphics; Apple Terminal
shows image previews as colored character art. For protected folders, grant
Full Disk Access to the terminal app you use to run `lf` under **System
Settings -> Privacy & Security -> Full Disk Access**.

## Desktop Controls

AeroSpace uses the Linux DWM key positions, with Option standing in for Super:

- `Alt+J/K` cycles focus; `Alt+Shift+J/K` moves windows through the stack
- `Alt+Shift+H/L` resizes the focused window (the increase/decrease directions are reversed from the old Mac bindings)
- `Alt+A` toggles window and screen-edge gaps between zero and their configured values
- `Alt+Ctrl+H/J/K/L` swaps windows directionally
- `Alt+1..9` switches workspaces
- `Alt+Shift+1..9` moves windows across workspaces
- `Alt+T/Y/U/I` selects tile or accordion layouts; `Alt+Shift+Space` toggles floating
- `Alt+F` toggles fullscreen, while `Alt+Q` and `Alt+C` close the focused window
- `Alt+X` and `Alt+Return` open WezTerm; `Alt+B` opens Glide; `Alt+R` opens `lf`
- `Command+J/K` scrolls terminal history by three lines per press; `Command+U/D` scrolls by page. Arrow bindings stay one line at a time, and `Alt+PageUp/PageDown` scrolls by page.
- Interactive `codex` launches use `--no-alt-screen`, so WezTerm and Apple Terminal can scroll Codex history with their normal scrollback keys. Apple Terminal loads its updated profile after it is quit and reopened.

macOS keeps some global shortcuts reserved. If a binding does not work, check
**System Settings -> Keyboard -> Keyboard Shortcuts** and grant Accessibility
permission to Aerospace.

## Layout

| Path | Purpose |
| --- | --- |
| `programs/Brewfile` | Homebrew formulae and casks |
| `install.sh` | Fresh-machine bootstrap |
| `aerospace/aerospace.toml` | Aerospace tiling configuration |
| `borders/bordersrc` | Focused-window border in the Linux Gruvbox palette |
| `karabiner/assets/complex_modifications/` | Caps Lock tap-Escape / hold-Option rule |
| `glide/` | Glide browser configuration fetched from Linux dotfiles |
| `lf/` | `lf` file manager config |
| `nvim/` | Neovim config fetched from Linux dotfiles, with macOS PDF and browser launching |
| `fastfetch/` | macOS system summary, adapted from the Linux profile |
| `programs/compiler` | Cross-platform document and code compiler used by Neovim |
| `programs/markdown-mermaid` | Mermaid to EPS conversion for Neovim PDF previews |
| `programs/topdf` | Command line document-to-PDF helper |
| `programs/compress` | Linux image and PDF compression workflow adapted to macOS GNU utilities |
| `programs/mdslides` | Markdown-to-PDF slide renderer using local Chrome |
| `programs/docxy` | Vim-mode launcher for Docxy's native macOS terminal tools |
| `programs/install-docxy` | SHA-256-verified installer for Docxy, `xlsxy`, and PDF rendering |
| `programs/toggle-aerospace-gaps` | `Alt+A` gap toggle for AeroSpace |
| `programs/sync-linux-shared-configs` | Login/hourly sync for portable Linux program configs |
| `programs/linux-nvim-macos.patch` | Native PDF and browser integration over the Linux Neovim config |
| `launchd/com.eqanahmad.linux-config-sync.plist` | Starts the shared-config updater at login and hourly |
| `karabiner/karabiner.json` | Active Caps Lock tap-Escape / hold-Option profile rule |
| `mutt/gruvbox.muttrc` | Linux Gruvbox mail theme for the installed NeoMutt terminal client |
| `mutt/neomutt-bindings.muttrc` | Vim-style keys and Linux mail workflow shortcuts |
| `claude/settings.json` | Claude Code Vim prompt mode, full-access default, and existing user preferences |
| `claude/keybindings.json` | Claude Code Linux-style `Ctrl+O` response copy binding |
| `programs/configure-ai-agents` | Preserves Codex user settings while applying the full-access and Vim defaults |
| `neomutt/neomuttrc` | Gmail IMAP/SMTP account settings; app password is read from macOS Keychain |
| `isyncrc` | Gmail IMAP to local Maildir synchronization settings for `mbsync` |
| `launchd/com.eqanahmad.neomutt-gmail-sync.plist` | Starts Gmail Maildir sync at login and every five minutes |
| `skhd/` | SKHD hotkeys, linked to `~/.skhdrc` |
| `wezterm/` | Native macOS terminal with Linux `st` colors, scrollback keys, and no title bar |
| `programs/configure-terminal-scroll` | Adds Command+J/K and Command+U/D scroll actions to Apple Terminal's Basic profile |
| `programs/store-neomutt-gmail-password` | Stores the copied Gmail app password in macOS Keychain without displaying it |
| `programs/mail-sync` | Prioritized, pull-only Gmail synchronization with a macOS lock and background log |
| `programs/neomutt-*` | Message copy, Neovim editor, `lf` attachment picker, thread viewer, PDF sanitizer, and translation helpers |
| `programs/urlview` | Linux message link browser, adapted to `pbcopy` and Glide |
| `programs/sync-neomutt-gmail` | LaunchAgent entry point for the background Gmail sync |
| `yabai/` | Yabai config |
| `zsh/` | zsh modules sourced by `~/.zshrc` |
