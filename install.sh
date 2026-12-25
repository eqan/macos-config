#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
backup_stamp="$(date +%Y%m%d%H%M%S)"

info() {
  printf '\033[36m==>\033[0m %s\n' "$*"
}

warn() {
  printf '\033[33mwarning:\033[0m %s\n' "$*" >&2
}

die() {
  printf '\033[31merror:\033[0m %s\n' "$*" >&2
  exit 1
}

if [[ "$(uname -s)" != "Darwin" ]]; then
  die "This bootstrap targets macOS."
fi

if [[ "$(cd "$repo_root" && pwd -P)" != "$(cd "$HOME/.config" && pwd -P)" ]]; then
  warn "This repo is expected to live at ~/.config."
  warn "Current path: $repo_root"
fi

info "Checking app configs stored under ~/.config..."
for config_path in wezterm/wezterm.lua neomutt/neomuttrc \
		mutt/gruvbox.muttrc mutt/neomutt-bindings.muttrc \
		claude/settings.json claude/keybindings.json programs/configure-ai-agents isyncrc \
		programs/sync-linux-shared-configs programs/linux-nvim-macos.patch \
		launchd/com.eqanahmad.linux-config-sync.plist karabiner/karabiner.json; do
  [[ -f "$repo_root/$config_path" ]] || die "Required config is missing: $config_path"
done

if ! xcode-select -p >/dev/null 2>&1; then
  warn "Xcode Command Line Tools are required. macOS will open the installer now."
  xcode-select --install || true
  warn "Re-run ./install.sh after Command Line Tools finish installing."
  exit 0
fi

if ! command -v brew >/dev/null 2>&1; then
  info "Installing Homebrew..."
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

command -v brew >/dev/null 2>&1 || die "Homebrew is still unavailable after installation."

info "Installing packages from programs/Brewfile..."
brew tap FelixKratz/formulae >/dev/null
if brew help trust >/dev/null 2>&1; then
  brew trust --formula felixkratz/formulae/borders >/dev/null
fi
brew bundle --no-upgrade --file "$repo_root/programs/Brewfile"

if command -v borders >/dev/null 2>&1; then
  chmod +x "$repo_root/borders/bordersrc"
  brew services start felixkratz/formulae/borders >/dev/null 2>&1 || warn "JankyBorders did not start; run 'brew services start felixkratz/formulae/borders' to retry."
fi

backup_path() {
  local path="$1"
  if [[ -e "$path" || -L "$path" ]]; then
    local backup="${path}.pre-dotfiles-mac.${backup_stamp}"
    mv "$path" "$backup"
    info "Backed up $path -> $backup"
  fi
}

link_file() {
  local source="$1"
  local target="$2"
  mkdir -p "$(dirname "$target")"
  if [[ -L "$target" && "$(readlink "$target")" == "$source" ]]; then
    info "Already linked $target"
    return
  fi
  backup_path "$target"
  ln -s "$source" "$target"
  info "Linked $target"
}

info "Installing files macOS expects outside ~/.config..."
link_file "$repo_root/zsh/.zshrc" "$HOME/.zshrc"
link_file "$repo_root/skhd/skhdrc" "$HOME/.skhdrc"
link_file "$repo_root/claude/settings.json" "$HOME/.claude/settings.json"
link_file "$repo_root/claude/keybindings.json" "$HOME/.claude/keybindings.json"
link_file "$repo_root/programs/configure-ai-agents" "$HOME/.local/bin/configure-ai-agents"
chmod +x "$repo_root/programs/configure-ai-agents"
"$HOME/.local/bin/configure-ai-agents"
mkdir -p "$HOME/.local/bin"
link_file "$repo_root/programs/compiler" "$HOME/.local/bin/compiler"
link_file "$repo_root/programs/markdown-mermaid" "$HOME/.local/bin/markdown-mermaid"
link_file "$repo_root/programs/topdf" "$HOME/.local/bin/topdf"
link_file "$repo_root/programs/compress" "$HOME/.local/bin/compress"
link_file "$repo_root/programs/mdslides" "$HOME/.local/share/mdslides"
link_file "$repo_root/programs/mdslides-launcher" "$HOME/.local/bin/mdslides"
link_file "$repo_root/programs/docxy" "$HOME/.local/bin/docxy"
link_file "$repo_root/programs/install-docxy" "$HOME/.local/bin/install-docxy"
link_file "$repo_root/programs/configure-terminal-scroll" "$HOME/.local/bin/configure-terminal-scroll"
link_file "$repo_root/programs/store-neomutt-gmail-password" "$HOME/.local/bin/store-neomutt-gmail-password"
link_file "$repo_root/programs/sync-neomutt-gmail" "$HOME/.local/bin/sync-neomutt-gmail"
link_file "$repo_root/programs/mail-sync" "$HOME/.local/bin/mail-sync"
for helper in neomutt-copy-content neomutt-editor neomutt-lf-attach \
		neomutt-sanitize-pdf neomutt-thread-view neomutt-translate urlview; do
	link_file "$repo_root/programs/$helper" "$HOME/.local/bin/$helper"
done
mail_sync_label="com.eqanahmad.neomutt-gmail-sync"
mail_sync_agent="$HOME/Library/LaunchAgents/$mail_sync_label.plist"
if launchctl print "gui/$(id -u)/$mail_sync_label" >/dev/null 2>&1; then
  info "Gmail sync agent is already loaded."
else
  link_file "$repo_root/launchd/$mail_sync_label.plist" "$mail_sync_agent"
  launchctl bootstrap "gui/$(id -u)" "$mail_sync_agent"
fi
linux_config_sync_label="com.eqanahmad.linux-config-sync"
linux_config_sync_agent="$HOME/Library/LaunchAgents/$linux_config_sync_label.plist"
chmod +x "$repo_root/programs/sync-linux-shared-configs"
link_file "$repo_root/launchd/$linux_config_sync_label.plist" "$linux_config_sync_agent"
if launchctl print "gui/$(id -u)/$linux_config_sync_label" >/dev/null 2>&1; then
  launchctl kickstart -k "gui/$(id -u)/$linux_config_sync_label"
else
  launchctl bootstrap "gui/$(id -u)" "$linux_config_sync_agent"
fi
caps_escape_label="com.eqanahmad.hidutil.caps-escape"
caps_escape_agent="$HOME/Library/LaunchAgents/$caps_escape_label.plist"
if launchctl print "gui/$(id -u)/$caps_escape_label" >/dev/null 2>&1; then
  launchctl bootout "gui/$(id -u)" "$caps_escape_agent" >/dev/null 2>&1 || true
fi
launchctl disable "gui/$(id -u)/$caps_escape_label" >/dev/null 2>&1 || true
if [[ -L "$caps_escape_agent" && "$(readlink "$caps_escape_agent")" == "$repo_root/launchd/$caps_escape_label.plist" ]]; then
  rm -f "$caps_escape_agent"
fi
/usr/bin/hidutil property --set '{"UserKeyMapping":[]}' >/dev/null

chmod +x "$repo_root/lf/open.sh" "$repo_root/lf/preview.sh" \
	"$repo_root/programs/toggle-aerospace-gaps" \
	"$repo_root/programs/compiler" "$repo_root/programs/markdown-mermaid" \
	"$repo_root/programs/compress" "$repo_root/programs/mdslides-launcher" \
	"$repo_root/programs/docxy" "$repo_root/programs/install-docxy"
chmod +x "$repo_root/programs/configure-terminal-scroll"
chmod +x "$repo_root/programs/store-neomutt-gmail-password"
chmod +x "$repo_root/programs/sync-neomutt-gmail" "$repo_root/programs/mail-sync" \
	"$repo_root/programs/neomutt-copy-content" "$repo_root/programs/neomutt-editor" \
	"$repo_root/programs/neomutt-lf-attach" "$repo_root/programs/neomutt-sanitize-pdf" \
	"$repo_root/programs/neomutt-thread-view" "$repo_root/programs/neomutt-translate" \
	"$repo_root/programs/urlview"
chmod +x "$repo_root/programs/topdf"
chmod 600 "$repo_root/isyncrc"

info "Configuring Apple Terminal Vim-style scrollback keys..."
"$HOME/.local/bin/configure-terminal-scroll"

info "Installing the verified Docxy macOS terminal tools..."
if ! "$HOME/.local/bin/install-docxy"; then
	warn "Docxy could not be installed; run ~/.local/bin/install-docxy to retry."
fi

if command -v npm >/dev/null 2>&1; then
  info "Installing or updating OpenAI Codex CLI..."
  npm install --global @openai/codex@latest
else
  warn "npm is unavailable; skipping OpenAI Codex CLI."
fi

info "Applying lightweight macOS defaults..."
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write NSGlobalDomain InitialKeyRepeat -int 12
defaults write NSGlobalDomain KeyRepeat -int 2
defaults write com.apple.finder AppleShowAllFiles -bool true
defaults write com.apple.finder CreateDesktop -bool false
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock show-recents -bool false
mkdir -p "$HOME/Pictures/Screenshots"
defaults write com.apple.screencapture location -string "$HOME/Pictures/Screenshots"

killall Finder >/dev/null 2>&1 || true
killall Dock >/dev/null 2>&1 || true

info "Starting GUI utilities when available..."
for app in Maccy Shottr Glide Karabiner-Elements; do
  open -gja "$app" >/dev/null 2>&1 || true
done

if command -v aerospace >/dev/null 2>&1; then
  aerospace reload-config >/dev/null 2>&1 || true
  warn "Grant Accessibility permission to Aerospace if tiling shortcuts do not work."
fi

info "Dotfiles macOS bootstrap completed."
