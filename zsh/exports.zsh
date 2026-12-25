#!/bin/sh
# HISTFILE="$XDG_DATA_HOME"/zsh/history
HISTSIZE=1000000
SAVEHIST=1000000
export EDITOR="nvim"
export TERMINAL="wezterm"
export XDG_CONFIG_HOME="$HOME/.config"
# Keep Claude Code's transcript in WezTerm/Terminal scrollback, like Linux st.
export CLAUDE_CODE_DISABLE_ALTERNATE_SCREEN=1
# export BROWSER="firefox"
export PATH="$HOME/.local/bin":$PATH
export PATH="$HOME/.docker/bin":$PATH
# export PATH="$HOME/.local/nvim-macos-arm64/bin":$PATH
export MANPAGER='nvim +Man!'
export MANWIDTH=999
export PATH=$HOME/.cargo/bin:$PATH
export PATH=$HOME/.local/share/go/bin:$PATH
export GOPATH=$HOME/.local/share/go
export PATH=$HOME/.fnm:$PATH
export PATH="$HOME/.local/share/neovim/bin":$PATH
export PATH="$HOME/.local/share/bob/nvim-bin":$PATH
export HOMEBREW_NO_ANALYTICS=1
export HOMEBREW_NO_ENV_HINTS=1
if command -v brew >/dev/null 2>&1; then
  llvm_bin="$(brew --prefix llvm 2>/dev/null)/bin"
  [ -d "$llvm_bin" ] && export PATH="$llvm_bin:$PATH"
fi
#export PATH="$PATH:./node_modules/.bin"
if command -v fnm >/dev/null 2>&1; then
  eval "$(fnm env)"
fi
if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh)"
fi
# eval "`pip completion --zsh`"

case "$(uname -s)" in

Darwin)
	# echo 'Mac OS X'
  unset XDG_CURRENT_DESKTOP
  export DYLD_LIBRARY_PATH=/opt/homebrew/lib/
  export DYLD_FALLBACK_LIBRARY_PATH=/opt/homebrew/lib
	;;

Linux)
	: "${XDG_CURRENT_DESKTOP:=Wayland}"
	export XDG_CURRENT_DESKTOP
	;;

CYGWIN* | MINGW32* | MSYS* | MINGW*)
	# echo 'MS Windows'
	;;
*)
	# echo 'Other OS'
	;;
esac
