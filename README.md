# dotfiles

## Install

### All settings (root installer)

```bash
# Linux / macOS
bash install.sh

# 何が変わるかだけを表示する (何も変更しない)
bash install.sh --dry-run

# Windows (PowerShell as Administrator)
powershell -ExecutionPolicy Bypass -File install.ps1

# 何が変わるかだけを表示する (何も変更しない)
powershell -ExecutionPolicy Bypass -File install.ps1 --dry-run
```

### Individual app

```bash
# Linux / macOS
bash vscode/install.sh

# Windows (PowerShell as Administrator)
powershell -ExecutionPolicy Bypass -File vscode\install.ps1
```

## Structure

| Directory | Target | Note |
|-----------|--------|------|
| `git/` | `~/.gitconfig` | 下記。Linux / macOS で delta があれば `~/.gitconfig.os` も |
| `vim/` | `~/.vimrc` | |
| `nvim/` | `~/.config/nvim/init.lua` | |
| `vscode/` | OS-dependent VS Code User dir | |
| `ghostty/` | `~/.config/ghostty/config` | Linux / macOS のみ |
| `zsh/` | `~/.zshrc` | Linux / macOS のみ |
| `gnome/` | dconf (power / mouse / tiling / appearance)、壁紙 | GNOME セッションのみ。リンクではなく dconf への書き込みと、壁紙のコピー |
| `karabiner/` | `~/.config/karabiner` | macOS のみ。ディレクトリごとリンク |
| `alttab/` | AltTab (defaults) | macOS のみ。リンクではなく `defaults import` |
| `herdr/` | `~/.config/herdr/config.toml` | Linux / macOS |
| `gh/` | `~/.config/gh-dash/config.yml` | Linux / macOS で delta があるときのみ。Linux は `gh-dash.yml`、macOS は `macos.gh-dash.yml` をリンクする。gh の pager も delta にする (リンクではなく `gh config set`) |
| `claude/` | `~/.claude/CLAUDE.md` | Claude Code の全セッション共通のルール |
| `bin/` | `~/.local/bin/` | 自作コマンド。`hs` は Linux / macOS、`unzipjp` は Linux のみ |
| `hhkb/` | - | HHKB keyboard layout (manual) |

## Note

- Windows ではシンボリックリンク作成に管理者権限が必要
- 既存ファイルがある場合は `.bak` に退避される。`.bak` がすでにあれば `.bak.<日時>` に退避する。不要になった退避ファイルは手で消す
- 何度流してもよい。すでにリンク済みのものは変更しない
- どこに clone しても動く。置き場所を変えたら install.sh を流し直す
- インストーラはシンボリックリンクを張るだけで、ソフトウェアのインストールはしない

## git

identity が設定されていない場所ではコミットできない。どこでどの identity を使うかは、
マシンごとに `~/.gitconfig.local` (dotfiles の外) に書く。

```ini
# ~/.gitconfig.local
[includeIf "gitdir:~/personal/"]
	path = ~/.config/git/personal.gitconfig
```

```ini
# ~/.config/git/personal.gitconfig
[user]
	name = Your Name
	email = you@example.com
```

## delta / gh extension

以下は任意。Linux / macOS では、delta を入れてから `install.sh` を流すと、git と gh の差分表示が delta になり、gh-dash の設定がリンクされる。

```bash
brew install git-delta
gh extension install dlvhdr/gh-dash
gh extension install github/gh-stack
```

## zsh

以下は入っていれば自動でいい感じに有効化される

| ツール | 効果 |
|--------|------|
| `fzf` | Ctrl-R 履歴検索 / Ctrl-T ファイル選択 / Alt-C ディレクトリ移動 |
| `zoxide` | `z` で頻度順のディレクトリジャンプ |
| `eza` | `ls` `ll` `la` `lt` をアイコン + git 状態付きに差し替え |
| `bat` | man ページのシンタックスハイライト、fzf のプレビュー |
| `fd` | fzf の検索バックエンド (`.git` などを除外) |
| `zsh-autosuggestions` | 履歴からのゴーストテキスト補完 (Ctrl-Space で確定) |
| `zsh-syntax-highlighting` | 入力行のシンタックスハイライト |

```bash
# 任意ツール (Ubuntu)
sudo apt install fzf zoxide eza bat fd-find

# 任意プラグイン
git clone https://github.com/zsh-users/zsh-autosuggestions \
  ~/.local/share/zsh/plugins/zsh-autosuggestions
git clone https://github.com/zsh-users/zsh-syntax-highlighting \
  ~/.local/share/zsh/plugins/zsh-syntax-highlighting

# ログインシェルを zsh にする
chsh -s "$(command -v zsh)"
```

環境固有の設定は `~/.zshrc.local` に書けば読み込まれる (git 管理外)。

## gnome

GNOME の設定は dconf (バイナリ DB) にあるためシンボリックリンクできない。
`apps/gnome/settings.ini` をテキストの正として dconf とやり取りする。

```bash
bash apps/gnome/install.sh --dry-run   # 上書きされるキーの今の値と新しい値を表示する
bash apps/gnome/install.sh   # settings.ini -> システム (変わるキーの今の値は ~/.local/state/dotfiles/gnome/ に残る)
bash apps/gnome/export.sh    # システム -> settings.ini (git diff で確認)
```

`settings.ini` は `export.sh` の生成物なので直接編集しない。値を変えるときは GNOME の
設定 UI か `gsettings` で変更してから `export.sh` を実行する。
対象を増やすときは `export.sh` の `PATHS` (サブツリー) または `KEYS` (個別キー) に追記してから `export.sh` を実行する。

壁紙は `images/wallpaper-light.png` と `images/wallpaper-dark.png`。`install.sh` が `~/.local/share/backgrounds/` にコピーする。
替えるときは `images/` の画像を差し替えて `install.sh` を実行する。

管理対象は以下のみ。他のキーには一切触れない。

| キー | 意味 |
|------|------|
| `settings-daemon/plugins/power/sleep-inactive-ac-type` | 電源接続時の自動サスペンド動作 (`nothing` で無効) |
| `settings-daemon/plugins/power/sleep-inactive-ac-timeout` | 同上のタイムアウト秒数 (`type='nothing'` の間は未使用) |
| `desktop/session/idle-delay` | 画面のブランク表示までの秒数。設定 UI の「電源」パネル内 |
| `desktop/peripherals/mouse/speed` | ポインタ速度 (-1.0 〜 1.0) |
| `shell/extensions/tiling-assistant/toggle-maximize-tophalf-timer` | 上端で最大化から上半分配置に切り替わるまでの時間。60000 ms (60秒) に延ばして通常のドラッグ中の切り替えを抑制 |
| `desktop/background/picture-uri` | ライトモードの壁紙 |
| `desktop/background/picture-uri-dark` | ダークモードの壁紙 |
| `desktop/background/picture-options` | 壁紙の表示方法 |
| `desktop/interface/accent-color` | アクセントカラー |
| `desktop/wm/preferences/titlebar-font` | タイトルバーのフォント |
| `shell/extensions/dash-to-panel/trans-use-custom-gradient` | パネルのグラデーションを独自の設定にする |
| `shell/extensions/dash-to-panel/trans-gradient-bottom-color` | パネルのグラデーションの下端の色 |
| `shell/extensions/dash-to-panel/trans-gradient-bottom-opacity` | パネルのグラデーションの下端の不透明度 |
| `shell/extensions/dash-to-panel/trans-use-custom-opacity` | パネルの不透明度を独自の設定にする |
| `shell/extensions/dash-to-panel/trans-panel-opacity` | パネルの不透明度 |
| `shell/extensions/dash-to-panel/trans-use-dynamic-opacity` | ウィンドウの状態に応じてパネルの不透明度を変える |
| `shell/extensions/dash-to-panel/trans-dynamic-behavior` | パネルの不透明度を変える条件 |

`dconf dump /` の全体をコミットしないこと。通知許可やウィンドウ位置など、
アプリを起動するたびに増える状態値が混ざって diff が読めなくなる。

## karabiner

GUI が `karabiner.json` を atomic rename で書き換えるため、ファイル単位のリンクは剥がれる。
`~/.config/karabiner` をディレクトリごとリンクしており、GUI での変更はそのままリポジトリの
diff に現れる (`automatic_backups/` は gitignore 済み)。

## alttab

AltTab の設定は defaults (plist) にあるため gnome と同じ export/import 方式。

```bash
bash apps/alttab/install.sh --dry-run   # 今の設定との差を表示する
bash apps/alttab/install.sh   # settings.plist -> システム (起動中なら AltTab を再起動。今の設定は ~/.local/state/dotfiles/alttab/ に残る)
bash apps/alttab/export.sh    # システム -> settings.plist (git diff で確認)
```

`settings.plist` は `export.sh` の生成物なので直接編集しない。AltTab の設定 UI で変更して
から `export.sh` を実行する。テレメトリ・ウィンドウ位置・アップデータ記録などの状態値は
export 時に除外される。

## vscode

Syncの関係で新しくprofileを作る事
