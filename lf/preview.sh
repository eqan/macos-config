#!/usr/bin/env sh
set -eu

path="${1:?path required}"
width="${2:-40}"
height="${3:-20}"

case "$width" in ''|*[!0-9]*) width=40 ;; esac
case "$height" in ''|*[!0-9]*) height=20 ;; esac
[ "$width" -gt 0 ] || width=1
[ "$height" -gt 0 ] || height=1

render_image() {
  if command -v chafa >/dev/null 2>&1; then
    if [ "${TERM_PROGRAM:-}" = "WezTerm" ]; then
      chafa --format=sixels --optimize=9 --animate=off --polite=on \
        --size="${width}x${height}" -- "$1"
    else
      chafa --format=symbols --symbols=all --colors=full \
        --size="${width}x${height}" --relative=off -- "$1"
    fi
  else
    file "$1"
  fi
}

if [ -d "$path" ]; then
  ls -la "$path" | sed -n '1,80p'
  exit 0
fi

mime="$(file --dereference --brief --mime-type -- "$path" 2>/dev/null || true)"

case "$mime" in
  image/*)
    render_image "$path" || file "$path"
    ;;
  application/pdf)
    if command -v pdftotext >/dev/null 2>&1; then
      text_preview="$(pdftotext -f 1 -l 2 -layout -- "$path" - 2>/dev/null | fold -s -w "$width" | sed -n '1,100p' || true)"
      if [ -n "$text_preview" ]; then
        printf '%s\n' "$text_preview"
        exit 0
      fi
    fi
    if command -v pdftoppm >/dev/null 2>&1 && command -v chafa >/dev/null 2>&1; then
      tmpdir="$(mktemp -d "${TMPDIR:-/tmp}/lf-preview.XXXXXX")" || exit 0
      trap 'rm -f "$tmpdir"/*; rmdir "$tmpdir" 2>/dev/null || true' EXIT HUP INT TERM
      if pdftoppm -f 1 -l 1 -singlefile -scale-to 1000 -png \
        -- "$path" "$tmpdir/page" >/dev/null 2>&1 && [ -s "$tmpdir/page.png" ]; then
        render_image "$tmpdir/page.png" || true
      else
        file "$path"
      fi
    else
      file "$path"
    fi
    ;;
  video/*)
    if command -v ffmpegthumbnailer >/dev/null 2>&1 && command -v chafa >/dev/null 2>&1; then
      tmpdir="$(mktemp -d "${TMPDIR:-/tmp}/lf-preview.XXXXXX")" || exit 0
      trap 'rm -f "$tmpdir"/*; rmdir "$tmpdir" 2>/dev/null || true' EXIT HUP INT TERM
      if ffmpegthumbnailer -i "$path" -o "$tmpdir/video.png" -s 512 >/dev/null 2>&1 && [ -s "$tmpdir/video.png" ]; then
        render_image "$tmpdir/video.png" || true
      else
        file "$path"
      fi
    else
      file "$path"
    fi
    ;;
  application/vnd.openxmlformats-officedocument.wordprocessingml.document|application/msword|application/rtf)
    if command -v textutil >/dev/null 2>&1; then
      textutil -convert txt -stdout "$path" 2>/dev/null | sed -n '1,120p' || file "$path"
    else
      file "$path"
    fi
    ;;
  application/zip|application/x-zip|application/x-zip-compressed)
    if command -v unzip >/dev/null 2>&1; then
      unzip -l "$path" 2>/dev/null | sed -n '1,60p' || file "$path"
    else
      file "$path"
    fi
    ;;
  application/x-tar|application/gzip|application/x-gzip)
    if command -v tar >/dev/null 2>&1; then
      tar -tf "$path" 2>/dev/null | sed -n '1,60p' || file "$path"
    else
      file "$path"
    fi
    ;;
  text/*|application/json|application/xml|application/x-yaml)
    if command -v bat >/dev/null 2>&1; then
      bat --plain --color=always --paging=never --terminal-width="$width" -- "$path" 2>/dev/null || true
    else
      sed -n '1,120p' "$path"
    fi
    ;;
  *)
    file "$path"
    ;;
esac
