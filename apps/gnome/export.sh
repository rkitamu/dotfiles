#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
OUT="$SCRIPT_DIR/settings.ini"

# 管理対象のサブツリー。settings.ini のセクションと揃えること。
PATHS=(
  /org/gnome/settings-daemon/plugins/power/
  /org/gnome/desktop/session/
  /org/gnome/desktop/peripherals/mouse/
)

# 拡張機能の設定は必要なキーだけを管理する。
KEYS=(
  /org/gnome/shell/extensions/tiling-assistant/toggle-maximize-tophalf-timer
  /org/gnome/desktop/interface/accent-color
  /org/gnome/desktop/wm/preferences/titlebar-font
  /org/gnome/desktop/background/picture-options
  /org/gnome/shell/extensions/dash-to-panel/trans-use-custom-gradient
  /org/gnome/shell/extensions/dash-to-panel/trans-gradient-bottom-color
  /org/gnome/shell/extensions/dash-to-panel/trans-gradient-bottom-opacity
  /org/gnome/shell/extensions/dash-to-panel/trans-use-custom-opacity
  /org/gnome/shell/extensions/dash-to-panel/trans-panel-opacity
  /org/gnome/shell/extensions/dash-to-panel/trans-use-dynamic-opacity
  /org/gnome/shell/extensions/dash-to-panel/trans-dynamic-behavior
)

if ! command -v dconf >/dev/null 2>&1; then
  echo "[gnome] dconf not found." >&2
  exit 1
fi

{
  echo "# GNOME settings (power / mouse / tiling / appearance)"
  echo "#"
  echo "# このファイルは apps/gnome/export.sh の生成物。直接編集しないこと。"
  echo "# 値を変えるときは GNOME の設定 UI か gsettings で変更してから export.sh を実行する。"
  echo "# 各キーの意味は README.md の gnome セクションを参照。"
  echo "#"
  echo "# 反映: bash apps/gnome/install.sh"

  for p in "${PATHS[@]}"; do
    body="$(dconf dump "$p" | tail -n +2)"   # 先頭の "[/]" 行を落とす
    [ -n "$body" ] || continue
    echo ""
    # /org/gnome/.../ -> [org/gnome/...]
    section="${p#/}"
    echo "[${section%/}]"
    printf '%s\n' "$body"
  done
  prev=""
  for key in "${KEYS[@]}"; do
    value="$(dconf read "$key")"
    [ -n "$value" ] || continue
    section="${key%/*}"
    if [ "$section" != "$prev" ]; then
      echo ""
      echo "[${section#/}]"
      prev="$section"
    fi
    printf '%s=%s\n' "${key##*/}" "$value"
  done

  # 壁紙は install.sh が置くコピーに固定なので、今の値は読まない。
  # $HOME は展開せずに書き、install.sh が展開する。
  cat <<'EOF'

[org/gnome/desktop/background]
picture-uri='file://$HOME/.local/share/backgrounds/wallpaper-light.png'
picture-uri-dark='file://$HOME/.local/share/backgrounds/wallpaper-dark.png'
EOF
} > "$OUT"

echo "[gnome] Wrote $OUT"
