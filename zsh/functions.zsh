# Short named directories from the Linux shell setup, adjusted for macOS paths.
hash -d cac="$HOME/.cache"
hash -d cf="$HOME/.config"
hash -d D="$HOME/Downloads"
hash -d d="$HOME/Documents"
hash -d dt="$HOME/.local/share"
hash -d h="$HOME"
hash -d m="$HOME/Music"
hash -d mn="/Volumes"
hash -d pp="$HOME/Pictures"
hash -d sc="$HOME/.local/bin"
hash -d src="$HOME/.local/src"
hash -d vv="$HOME/Movies"

# Find and edit one of the local helper scripts with fzf.
se() {
  local selected
  selected="$(command find "$HOME/.local/bin" -mindepth 1 -maxdepth 1 -type f -print 2>/dev/null | fzf)" || return
  [[ -n "$selected" ]] && "$EDITOR" "$selected"
}
