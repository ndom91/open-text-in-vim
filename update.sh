#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

APP="OpenInVim.app"
DEST="$HOME/Applications/$APP"
BACKUP="$DEST.bak"
backed_up=false

./build.sh
mkdir -p "$HOME/Applications"

if [[ -e "$DEST" || -L "$DEST" ]]; then
  if [[ -e "$BACKUP" || -L "$BACKUP" ]]; then
    i=1
    while [[ -e "$BACKUP.$i" || -L "$BACKUP.$i" ]]; do
      ((i += 1))
    done
    BACKUP="$BACKUP.$i"
  fi
  mv "$DEST" "$BACKUP"
  backed_up=true
  echo "Backed up existing app to $BACKUP"
fi

if ! mv "$APP" "$DEST"; then
  echo "Could not install $APP." >&2
  if "$backed_up"; then
    if [[ ! -e "$DEST" && ! -L "$DEST" ]] && mv "$BACKUP" "$DEST"; then
      echo "Restored the previous app to $DEST." >&2
    else
      echo "Could not restore the previous app. It remains at $BACKUP." >&2
    fi
  fi
  exit 1
fi

echo "Installed $DEST"
