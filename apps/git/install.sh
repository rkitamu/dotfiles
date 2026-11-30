#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=../../lib/common.sh
source "$SCRIPT_DIR/../../lib/common.sh"

echo "[git] Installing gitconfig..."
link_file "$SCRIPT_DIR/.gitconfig" "$HOME/.gitconfig" "git"

# .gitconfig は ~/.gitconfig.os があれば読み込む。delta が無いと git の表示が壊れるので、あるときだけ張る
if [ "$(uname -s)" = Linux ]; then
  if command -v delta >/dev/null 2>&1; then
    link_file "$SCRIPT_DIR/linux.gitconfig" "$HOME/.gitconfig.os" "git"
  else
    echo "[git] delta not found. linux.gitconfig skipped."
  fi
fi
