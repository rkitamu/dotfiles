#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=../../lib/common.sh
source "$SCRIPT_DIR/../../lib/common.sh"

echo "[git] Installing gitconfig..."
link_file "$SCRIPT_DIR/.gitconfig" "$HOME/.gitconfig" "git"

# .gitconfig は ~/.gitconfig.os があれば読み込む。delta が無いと git の表示が壊れるので、あるときだけ張る
case "$(uname -s)" in
  Darwin) OS_CONFIG="macos.gitconfig" ;;
  Linux) OS_CONFIG="linux.gitconfig" ;;
  *) OS_CONFIG="" ;;
esac
if [ -n "$OS_CONFIG" ]; then
  if command -v delta >/dev/null 2>&1; then
    link_file "$SCRIPT_DIR/$OS_CONFIG" "$HOME/.gitconfig.os" "git"
  else
    echo "[git] delta not found. $OS_CONFIG skipped."
  fi
fi
