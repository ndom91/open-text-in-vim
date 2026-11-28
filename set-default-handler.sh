#!/usr/bin/env bash
set -euo pipefail

# Make OpenInVim the default open handler for common text/code extensions.
# Requires duti: brew install duti
# Pass an app path as $1 to override the default location.

BUNDLE_ID="local.open-in-vim"
APP="${1:-$HOME/Applications/OpenInVim.app}"

command -v duti >/dev/null || { echo "Need duti: brew install duti"; exit 1; }
[ -d "$APP" ] || { echo "App not found: $APP (run ./build.sh and move it to ~/Applications)"; exit 1; }

# Make sure LaunchServices knows about the app + its bundle id.
LSREGISTER="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"
"$LSREGISTER" -f "$APP"

EXTS=(
  txt text md markdown mdown rst org log conf config cfg ini toml yaml yml
  json jsonc xml csv tsv env
  sh bash zsh fish
  js mjs cjs ts tsx jsx
  py rb go rs c h cpp cc hpp cs java kt swift php lua vim
  css scss sass sql
)

failed=0
for ext in "${EXTS[@]}"; do
  if error=$(duti -s "$BUNDLE_ID" ".$ext" all 2>&1); then
    echo "  .$ext -> OpenInVim"
  else
    echo "  .$ext -> FAILED${error:+: $error}" >&2
    failed=1
  fi
done

if (( failed )); then
  echo "Some extensions could not be registered. Check the errors above." >&2
  exit 1
fi

echo "Done."
echo "Verify one with: duti -x txt"
