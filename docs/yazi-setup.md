# Yazi ファイルマネージャー設定ガイド

## 概要

Yazi は Rust 製の高速ファイルマネージャーです。`install.sh` でインストールされ、設定は `config/yazi/yazi.toml` からリンクされます。

## 設定ファイル

- リポジトリ: `config/yazi/yazi.toml`
- 実体リンク先: `~/.config/yazi/yazi.toml`

## 基本操作

| キー | 動作 |
| :--- | :--- |
| `h` / `l` | 親/子ディレクトリへ移動 |
| `j` / `k` | カーソル移動 |
| `Enter` | 開く |
| `q` | 終了 |

## Helix 連携

現在の設定では opener に Helix を登録済みです。

```toml
[opener]
edit = [{ run = 'hx "$@"', block = true, desc = "Edit with Helix" }]
```

## よく使う運用

```bash
# 起動
yazi

# Helix で編集
# (Yazi 内で edit opener を利用)
```

## トラブルシューティング

### 画像プレビューが表示されない

- ターミナル側の画像表示方式サポートを確認
- WSL2 の場合、端末エミュレータの仕様差で表示できない場合があります

### ファイルを開くコマンドが見つからない

`config/yazi/yazi.toml` の `[opener]` で指定しているコマンド (`hx`, `xdg-open`, `vlc`) の存在を確認してください。
