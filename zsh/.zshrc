export ZDOTDIR="$HOME/.config/zsh"

# Keep the existing macOS Oh My Zsh theme and git plugin.
export ZSH="$HOME/.oh-my-zsh"
export ZSH_COMPDUMP="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/.zcompdump"
mkdir -p "${ZSH_COMPDUMP:h}"
ZSH_THEME="robbyrussell"
plugins=(git)
[[ -r "$ZSH/oh-my-zsh.sh" ]] && source "$ZSH/oh-my-zsh.sh"

# Preserve the existing Python, Conda, Node, and MetaTrader shell setup.
export PATH="$HOME/miniconda3/bin:$PATH"
export NVM_DIR="$HOME/.nvm"
[[ -s "$NVM_DIR/nvm.sh" ]] && source "$NVM_DIR/nvm.sh"
[[ -s "$NVM_DIR/bash_completion" ]] && source "$NVM_DIR/bash_completion"
if command -v conda >/dev/null 2>&1; then
  eval "$(conda shell.zsh hook 2>/dev/null)"
elif [[ -r "/opt/homebrew/Caskroom/miniconda/base/etc/profile.d/conda.sh" ]]; then
  source "/opt/homebrew/Caskroom/miniconda/base/etc/profile.d/conda.sh"
fi
alias mql5dir="cd '$HOME/Library/Application Support/net.metaquotes.wine.metatrader5/drive_c/Program Files/MetaTrader 5/MQL5'"
alias mql4dir="cd '$HOME/Library/Application Support/net.metaquotes.wine.metatrader4/drive_c/Program Files (x86)/MetaTrader 4/MQL4'"
export python3="/usr/local/opt/python@3.12/bin:$PATH"
alias code="code"

for file in "$ZDOTDIR"/exports.zsh "$ZDOTDIR"/aliases.zsh "$ZDOTDIR"/functions.zsh; do
  if [ -r "$file" ]; then
    source "$file"
  fi
done

# Homebrew's fzf integration supplies the standard Ctrl-R/Ctrl-T widgets.
export FZF_DEFAULT_OPTS="--layout=reverse --height 40%"
bindkey -v
KEYTIMEOUT=1
if command -v brew >/dev/null 2>&1; then
  fzf_bindings="$(brew --prefix fzf 2>/dev/null)/shell/key-bindings.zsh"
  fzf_completion="$(brew --prefix fzf 2>/dev/null)/shell/completion.zsh"
  [ -r "$fzf_bindings" ] && source "$fzf_bindings"
  [ -r "$fzf_completion" ] && source "$fzf_completion"
fi

# Keep the Linux shell's vi editing and suggestions on macOS. Homebrew resolves
# the correct plugin paths for both Apple Silicon and Intel installations.
lfcd() {
  local dirfile
  dirfile="$(mktemp -t lfcd)" || return
  lf -last-dir-path="$dirfile" "$@"
  if [ -s "$dirfile" ]; then
    local target
    target="$(<"$dirfile")"
    [ -d "$target" ] && [ "$target" != "$PWD" ] && cd -- "$target"
  fi
  rm -f "$dirfile"
}

lfcd-widget() {
  lfcd
  zle reset-prompt
}
zle -N lfcd-widget
bindkey -M viins '^o' lfcd-widget
bindkey -M vicmd '^o' lfcd-widget

fzf-file-dir-widget() {
  local selected
  selected="$(command find . -type f -print 2>/dev/null | fzf)" || return
  [ -n "$selected" ] && cd -- "$(dirname "$selected")"
  zle reset-prompt
}
zle -N fzf-file-dir-widget
bindkey -M viins '^f' fzf-file-dir-widget
bindkey -M vicmd '^f' fzf-file-dir-widget

if command -v brew >/dev/null 2>&1; then
  brew_prefix="$(brew --prefix)"
  autosuggestions="$brew_prefix/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
  syntax_highlighting="$brew_prefix/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
  [ -r "$autosuggestions" ] && source "$autosuggestions"
  [ -r "$syntax_highlighting" ] && source "$syntax_highlighting"
fi

