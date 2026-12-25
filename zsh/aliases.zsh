#!/bin/sh
alias j='z'
alias f='zi'
alias g='lazygit'
alias ka='killall'
alias yt='yt-dlp --embed-metadata -i'
alias yta='yt -x -f bestaudio/best'
alias ytt='yt --skip-download --write-thumbnail'
alias ccat='highlight --out-format=ansi'
alias compress='"$HOME/.local/bin/compress"'
alias vim='nvim'
alias vimdiff='nvim -d'
alias e='$EDITOR'
alias v='$EDITOR'
alias zsh-update-plugins="find "$ZDOTDIR/plugins" -type d -exec test -e '{}/.git' ';' -print0 | xargs -I {} -0 git -C {} pull -q"
alias nvimrc='nvim ~/.config/nvim/'
alias nman='bob'
alias sshk='wezterm ssh'
# alias lvim="env TERM=wezterm lvim"
# alias nvim="env TERM=wezterm nvim"

# Remarkable
alias remarkable_ssh='ssh root@10.11.99.1'
alias restream='restream -p'

# confirm before overwriting something
alias cp='cp -iv'
alias mv='mv -iv'
alias rm='rm -iv'

# easier to read disk
alias df='df -h'     # human-readable sizes
alias bc='bc -ql'
alias rsync='rsync -vrPlu'
alias mkd='mkdir -pv'
alias ffmpeg='ffmpeg -hide_banner'

# systemd
alias mach_list_systemctl="systemctl list-unit-files --state=enabled"

alias mach_java_mode="export SDKMAN_DIR="$HOME/.sdkman" && [[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh""


case "$(uname -s)" in

Darwin)
	# echo 'Mac OS X'
	# Keep Codex CLI output in terminal scrollback for Cmd+J/K navigation.
	alias codex='command codex --no-alt-screen --dangerously-bypass-approvals-and-sandbox -c tui.vim_mode_default=true -c check_for_update_on_startup=false'
	if command -v ggrep >/dev/null 2>&1; then
		alias grep='ggrep --color=auto'
		alias egrep='ggrep -E --color=auto'
		alias fgrep='ggrep -F --color=auto'
	else
		alias egrep='grep -E'
		alias fgrep='grep -F'
	fi
	alias free='memory_pressure'
	alias psmem='ps -A -o pid,comm,%mem | sort -nr -k3 | head -5'
	alias pscpu='ps -A -o pid,comm,%cpu | sort -nr -k3 | head -5'
	if command -v eza >/dev/null 2>&1; then
		alias ls='eza --icons --group-directories-first'
		alias ll='eza --long --header --icons --group-directories-first'
		alias la='eza --long --all --header --icons --group-directories-first'
		alias tree='eza --tree --icons'
	else
		alias ls='ls -G'
	fi
	;;

Linux)
	alias grep='grep --color=auto'
	alias egrep='egrep --color=auto'
	alias fgrep='fgrep --color=auto'
	alias free='free -m'
	alias psmem='ps auxf | sort -nr -k 4 | head -5'
	alias pscpu='ps auxf | sort -nr -k 3 | head -5'
	alias ls='ls --color=auto'
	;;

CYGWIN* | MINGW32* | MSYS* | MINGW*)
	# echo 'MS Windows'
	;;
*)
	# echo 'Other OS'
	;;
esac
