#!/usr/bin/env sh
set -eu

path="${1:?path required}"

if [ -d "$path" ]; then
  lf -remote "send ${id:-0} cd \"$path\"" 2>/dev/null || cd "$path"
  exit 0
fi

mime="$(file --mime-type --brief -- "$path" 2>/dev/null || true)"
extension="$(printf '%s' "${path##*.}" | tr '[:upper:]' '[:lower:]')"

case "$mime:$extension" in
  text/*:*|application/json:*|application/xml:*|application/x-yaml:*|application/x-shellscript:*|application/javascript:*|application/x-toml:*|*:txt|*:md|*:markdown|*:mdx|*:rst|*:org|*:tex|*:latex|*:json|*:yaml|*:yml|*:toml|*:ini|*:conf|*:cfg|*:xml|*:html|*:css|*:js|*:ts|*:tsx|*:jsx|*:py|*:rs|*:go|*:c|*:h|*:cpp|*:hpp|*:cs|*:java|*:lua|*:vim|*:sh|*:fish|*:sql|*:csv|*:rb|*:php|*:swift|*:kt|*:scala|*:svelte|*:vue|*:scss|*:sass|*:less|*:graphql|*:proto|*:make|*:mk|*:lock|*:log)
    # The opener runs asynchronously; ask lf to launch Neovim so it keeps the
    # active terminal and restores its screen when the editor exits.
    lf -remote "send ${id:-0} \$nvim \"\$f\""
    ;;
  *)
    # Let LaunchServices choose native Preview, QuickTime, or the user's app.
    open "$path"
    ;;
esac
