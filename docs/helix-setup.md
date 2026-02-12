# Helix エディター設定ガイド

## 概要

Helix は Rust 製のモダンなテキストエディターです。最初からLSP、Tree-sitter、マルチカーソルをサポートし、設定なしで高度な編集機能が使えます。

## インストール

Helixは`install.sh`スクリプトで自動インストールされます。

手動インストール:
```bash
# GitHub Releasesから最新版をダウンロード
VERSION=$(curl -s https://api.github.com/repos/helix-editor/helix/releases/latest | grep -oP '"tag_name": "\K(.*)(?=")')
curl -LO "https://github.com/helix-editor/helix/releases/download/${VERSION}/helix-${VERSION}-x86_64-linux.tar.xz"
tar -xf helix-${VERSION}-x86_64-linux.tar.xz
cp helix-${VERSION}-x86_64-linux/hx ~/.local/bin/
```

## 設定ファイル

### 場所
- 設定: `~/.config/helix/config.toml`
- テーマ: `~/.config/helix/themes/carbon-dark.toml`

### 主要設定

#### エディター設定
```toml
[editor]
line-number = "relative"        # 相対行番号
mouse = true                    # マウス操作有効
cursorline = true               # カーソル行ハイライト
auto-save = true                # 自動保存
bufferline = "always"           # バッファライン常時表示
color-modes = true              # モード別色分け
gutters = ["diagnostics", "spacer", "line-numbers", "spacer", "diff"]
rulers = [80, 120]              # 80文字/120文字位置に縦線
```

#### ファイルピッカー設定
```toml
[editor.file-picker]
hidden = false                  # 隠しファイル非表示
git-ignore = true               # .gitignore尊重
git-exclude = true              # .git/info/exclude尊重
max-depth = 6                   # 検索深度制限
```

#### LSP設定
```toml
[editor.lsp]
display-messages = true
display-inlay-hints = true
display-signature-help-docs = true
auto-signature-help = true
snippets = true
```

## 基本操作

### モード

| モード | 説明 | 入り方 |
|--------|------|--------|
| NORMAL | 通常モード | `Esc` |
| INSERT | 挿入モード | `i`, `a`, `o` など |
| SELECT | 選択モード | `v` |

### 移動

| キー | 動作 |
|------|------|
| `h`/`j`/`k`/`l` | 左/下/上/右 |
| `w`/`b` | 次の単語/前の単語 |
| `gg`/`G` | ファイル先頭/末尾 |
| `Ctrl-u`/`Ctrl-d` | 半ページ上/下 |
| `%` | 対応する括弧にジャンプ |

### 編集

| キー | 動作 |
|------|------|
| `i` | カーソル前に挿入 |
| `a` | カーソル後に挿入 |
| `o` | 下に新しい行を挿入 |
| `O` | 上に新しい行を挿入 |
| `d` | 削除（選択必要） |
| `c` | 変更（選択必要） |
| `y` | コピー（選択必要） |
| `p` | ペースト |
| `u` | アンドゥ |
| `U` | リドゥ |

### 選択

| キー | 動作 |
|------|------|
| `v` | 選択モード |
| `x` | 行選択 |
| `%` | ファイル全体選択 |
| `s` | 正規表現で選択 |
| `;` | 選択を縮小 |
| `Alt-;` | 選択を反転 |

### ファイル操作

| キー | 動作 |
|------|------|
| `Space f` | カレントディレクトリのファイル |
| `Space F` | プロジェクト全体検索 |
| `Space b` | バッファ一覧 |
| `:w` | 保存 |
| `:q` | 終了 |
| `:wq` | 保存して終了 |

### カスタムキーバインド

```toml
[keys.normal]
C-s = ":w"                                      # Ctrl+s: 保存
C-q = ":q"                                      # Ctrl+q: 終了
space.f = "file_picker_in_current_directory"    # Space+f: ファイルピッカー
space.F = "file_picker"                         # Space+F: 全体検索
space.b = "buffer_picker"                       # Space+b: バッファ
C-g = ":toggle-option lsp.display-inlay-hints"  # Ctrl+g: ヒント表示切替
```

## 補完機能

### LSP補完

1. コードを入力すると自動的に候補表示
2. `Ctrl+n`/`Ctrl+p`: 候補移動
3. `Tab`または`Enter`: 補完確定
4. `Esc`: キャンセル
5. `Ctrl+Space`: 強制表示

### LSPサーバーインストール

#### Rust
```bash
rustup component add rust-analyzer
```

#### Python
```bash
pip install python-lsp-server
```

#### JavaScript/TypeScript
```bash
npm install -g typescript-language-server typescript
```

#### Go
```bash
go install golang.org/x/tools/gopls@latest
```

### LSP確認
```bash
hx --health rust
hx --health python
```

## テーマ

### IBM Carbon Dark テーマ

設定済みのテーマ: `~/.config/helix/themes/carbon-dark.toml`

**特徴**:
- IBM Blueアクセント (#0f62fe)
- モノクロベース
- 見やすいシンタックスハイライト

### テーマ変更
```bash
# config.tomlで
theme = "carbon-dark"  # または "tokyonight", "dracula" など
```

利用可能テーマ一覧:
```bash
hx --health
```

## 便利な機能

### マルチカーソル

1. `C`: 下の同じ文字にカーソル追加
2. `Alt-C`: 上の同じ文字にカーソル追加
3. 編集操作が全カーソルに適用される

### 分割ウィンドウ

| キー | 動作 |
|------|------|
| `Ctrl-w v` | 縦分割 |
| `Ctrl-w s` | 横分割 |
| `Ctrl-w h/j/k/l` | ウィンドウ間移動 |
| `Ctrl-w q` | ウィンドウを閉じる |

### Git統合

- **ガッター表示**: 変更行に`+`/`~`/`-`マーク表示
- **ステータスライン**: 現在のブランチ名表示
- **git-delta**: `git diff`の美しい表示（別途設定）

## トラブルシューティング

### 補完が出ない

1. LSPサーバーインストール確認:
   ```bash
   hx --health <language>
   ```

2. LSP再起動:
   ```
   :lsp-restart
   ```

### 設定が反映されない

```bash
# 設定ファイル確認
hx ~/.config/helix/config.toml

# Helix再起動
```

### テーマが読み込まれない

```bash
# テーマファイルの場所確認
ls -la ~/.config/helix/themes/
```

## 参考リンク

- [Helix公式ドキュメント](https://docs.helix-editor.com/)
- [Helix GitHub](https://github.com/helix-editor/helix)
- [キーマップチートシート](https://docs.helix-editor.com/keymap.html)

---

**次のステップ**: [Docker設定](./docker-setup.md) | [Yazi設定](./yazi-setup.md)
