#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=../../lib/common.sh
source "$SCRIPT_DIR/../../lib/common.sh"

echo "[gh] Installing gh settings..."

case "$(uname -s)" in
  Darwin) DASH_CONFIG="macos.gh-dash.yml" ;;
  Linux) DASH_CONFIG="gh-dash.yml" ;;
  *)
    echo "[gh] Unsupported OS: $(uname -s). Skipped."
    exit 0
    ;;
esac

# gh-dash の設定も gh の pager も delta を使う
if ! command -v delta >/dev/null 2>&1; then
  echo "[gh] delta not found. Skipped."
  exit 0
fi

link_file "$SCRIPT_DIR/$DASH_CONFIG" "${XDG_CONFIG_HOME:-$HOME/.config}/gh-dash/config.yml" "gh"

if ! command -v gh >/dev/null 2>&1; then
  echo "[gh] gh not found. pager skipped."
  exit 0
fi

# gh は実行するだけで ~/.local/state/gh/device-id を作る。dry-run でも書かないように止める
export GH_TELEMETRY=false

OLD="$(gh config get pager)"
if [ "$OLD" = delta ]; then
  echo "[gh] OK pager = delta"
  exit 0
fi

note_change "gh config set pager delta"
if is_dry_run; then
  echo "[gh] (dry-run) change pager"
else
  echo "[gh] change pager"
fi
echo "          current: ${OLD:-(unset; default)}"
echo "          new:     delta"

if is_dry_run; then
  exit 0
fi

# gh の config.yml は gh が書き換えるのでリンクせず、値だけを書く。書く前の値を残す
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/gh"
mkdir -p "$STATE_DIR"
BACKUP="$STATE_DIR/pager-$(date +%Y%m%d%H%M%S)"
n=1
while [ -e "$BACKUP" ]; do
  BACKUP="$STATE_DIR/pager-$(date +%Y%m%d%H%M%S).$n"
  n=$((n + 1))
done
{
  echo "# Value before apps/gh/install.sh on $(date)"
  echo "# Restore: gh config set pager VALUE (empty: unset)"
  echo "pager=$OLD"
} > "$BACKUP"
echo "[gh] Saved current value to $BACKUP"

gh config set pager delta
