#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=../../lib/common.sh
source "$SCRIPT_DIR/../../lib/common.sh"

echo "[bin] Installing scripts..."
link_file "$SCRIPT_DIR/hs" "$HOME/.local/bin/hs" "bin"
if [ "$(uname -s)" = Linux ]; then
  link_file "$SCRIPT_DIR/unzipjp" "$HOME/.local/bin/unzipjp" "bin"
fi
