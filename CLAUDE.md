# dotfiles

- 構成: アプリごとに `apps/<app>/install.sh` を置き、`lib/common.sh` の `link_file` でシンボリックリンクを張る。ルートの `install.sh` に APPS 一覧。
  - `link_file` は、すでに正しいリンクなら何もしない（`OK` と表示）。別のもの（ファイル、ディレクトリ、別の場所へのリンク、切れたリンク）があれば `.bak` に退避してから張る。`.bak` がすでにあれば `.bak.<日時>`（さらに連番）にし、既存の退避は上書きしない。
  - `bash install.sh --dry-run`（または `DOTFILES_DRY_RUN=1`、個別の `apps/*/install.sh --dry-run` も可）は、退避先・リンク先・変更件数を表示するだけで何も書き換えない。
  - gnome（dconf）と alttab（defaults）、gh（`gh config set pager`）はリンクではなく import。違うキーだけを書き、書く前の値を `~/.local/state/dotfiles/<app>/` に残す。
  - gnome の壁紙（`images/wallpaper-{light,dark}.png`）は、dotfiles を移動しても切れないように、リンクではなく `~/.local/share/backgrounds/` へコピーする。`settings.ini` の `picture-uri` は `$HOME` を展開しない形で持ち、`install.sh` が展開する。
  - git の identity は dotfiles に置かない。`apps/git/.gitconfig` は `useConfigOnly = true` と `~/.gitconfig.os`・`~/.gitconfig.local` の include を持ち、どこでどの identity を使うかはマシンごとに `~/.gitconfig.local`（dotfiles の外）に書く。
- claude: `apps/claude/CLAUDE.md` → `~/.claude/CLAUDE.md`（Windows も `$HOME\.claude\CLAUDE.md`）。Claude Code の全セッションに効くユーザーのルール。`~/.claude` には履歴や認証情報が同居するので、ディレクトリではなくファイルだけをリンクする。
  - macOS では claude と vscode の `install.sh` は何もしない。macOS のマシンは `~/.claude/CLAUDE.md` と VS Code の設定を dotfiles の外で管理している。
- 編集は dotfiles 側のファイルで行い、リンク先（`~/.config` など）を直接触らない。
- OS で変わる設定は、共通のファイルに条件分岐で書かず、`apps/<app>/macos.*` / `linux.*` に分ける。
  - `install.sh` がその OS のファイルを `<リンク先>.os` としてリンクし、共通のファイルは `.os` があれば読み込む（ghostty の `config.os`、vim の `~/.vimrc.os`、git の `~/.gitconfig.os`）。
  - 読み込みの仕組みが無いアプリは、OS ごとのファイルを丸ごと持ち、その OS のファイルをリンクする（gh-dash は Linux が `gh-dash.yml`、macOS が `macos.gh-dash.yml`）。
  - 片方の OS で足した設定は、もう片方でも要ると確かめるまで OS 別のファイルに置く。共通のファイルに置くと、pull しただけで別のマシンの振る舞いが変わるため。

## 壊さないための決めごと

dotfiles は環境を壊しやすく、過去にも壊している（main の `install.sh` を流して手元の環境を何度も壊した）。次を守る。

- `install.sh` はリンクを張り替えるので、先に `bash install.sh --dry-run` を流して変更点を確かめてから本番を流す。流したあとに `--dry-run` が `0 change(s)` になることも確かめる。
- `install.sh` は何も削除しない。既存のファイルは `.bak` に退避するだけにする。退避された `.bak` の片付けはユーザーが手で行う（インストーラにも Claude にも消させない）。
- PR の説明は、ほかのマシン（macOS など）からでも経緯が追えるように丁寧に書く。次を入れる。
  - 背景（なぜ変えるか）
  - 変更点
  - 既存の環境での移行の手順（無ければ「不要」と書く）
  - 検証した範囲と、確かめていない範囲（例: macOS、Windows の `install.ps1`）

## 作業の進め方

- 依頼を満たす一番簡単な作りを選ぶ。頼まれていない機能は、あると便利という理由で足したり勧めたりしない。作りが見込みより複雑になったら、作り込まずに止めてユーザーに聞く。
- ユーザーに決めてもらうときは、文章で聞かず、AskUserQuestion（選択肢の入力画面）で聞く。選択肢の最後に必ず「質問」を入れる。「質問」が選ばれたら、分からない点を聞いて答え、同じ選択肢を出し直す。
- 一覧や表で複数の項目を示すときや、複数のことを聞くときは、1 項目ずつ番号を振る（S1、Q1 など）。複数のものを 1 行にまとめない。同じ会話の中では番号を変えない。
- 一覧や表では、「同」「同上」「〃」「S1 と同じ」のように省略せず、どの行も、その行だけで意味が分かるように書く。

## デスクトップテーマ（Ubuntu / GNOME Shell 50 / Dash to Panel v73）

- GTK: `apps/gtk/gtk-3.0.css` と `gtk-4.0.css` → `~/.config/gtk-{3,4}.0/gtk.css`。ヘッダーバーの高さだけ調整（47px → 28px）。
  - GTK3 と GTK4 は CSS パーサが違う（`:root` / `var()` は GTK4 のみ）ので分割している。
  - libadwaita のヘッダーバーの高さは `headerbar > windowhandle > box` の padding とボタンサイズで決まる。`headerbar` の min-height ではない。
  - 検証は `Gtk.CssProvider` でのパースチェックと `Adw.HeaderBar` の実測で行う。
- herdr: `apps/herdr/config.toml` の `[theme.custom]` にグリーン配色。`sidebar_bg` / `active_row_bg` / `selection_bg` は herdr 0.9.0 以上が必要。反映は `herdr server reload-config`。
