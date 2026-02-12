# My Ultimate WSL Environment

WSL2 で高速・再現可能な開発環境を構築するための dotfiles / セットアップスクリプト集です。
Rust 製ツールを中心に、設定管理と skills 管理を再利用可能な構成で提供します。

## できること

- `install.sh` でベース環境を自動セットアップ
- `config/link-manifest.tsv` 駆動で設定リンクを一元管理
- `agents/skills/shared` を単一ソースにして、各エージェントへ同期
- `versions.env` でツールバージョンを一元管理（`install.sh` / docs 共通）
- 既存設定を上書きせずバックアップしてからリンク

## 主なツール

| ツール | 用途 |
| :--- | :--- |
| Zsh + Starship | シェル / プロンプト |
| Zellij | ターミナルマルチプレクサ |
| Helix | エディタ |
| Yazi | ファイルマネージャ |
| gitui / git-delta | Git 操作 |
| oxker | Docker TUI |
| ripgrep / fd / bat / eza | CLI 生産性向上 |

## ディレクトリ構成

```text
.
├── agents/
│   └── skills/
│       ├── shared/       # 再利用可能な skills 本体
│       └── manifests/    # エージェント別の同期リスト
├── config/
│   ├── link-manifest.tsv # 設定リンク定義
│   └── ...               # 各ツール設定
├── docs/
├── scripts/            # 運用スクリプト (skills同期 / lint / docs生成)
├── versions.env
└── install.sh
```

## セットアップ

```bash
git clone <repository-url> ~/projects/my_envs
cd ~/projects/my_envs
./install.sh
```

### install.sh オプション

```bash
./install.sh --help
```

よく使う例:

```bash
# リンク処理だけ実行
./install.sh --link-only

# システム更新をスキップ
./install.sh --skip-system

# セットアップと同時に Codex skills も同期
./install.sh --sync-skills --skills-agent codex
```

## Skills の再利用運用

`agents/skills/shared` を共通カタログにして、manifest 経由で各エージェントへ反映します。

```bash
# Codex 既定先 (~/.codex/skills/local) へコピー
scripts/sync-agent-skills.sh --agent codex

# Claude 既定先 (~/.claude/skills) へシンボリックリンク
scripts/sync-agent-skills.sh --agent claude --mode link

# 出力先を指定
scripts/sync-agent-skills.sh --agent cursor --dest /tmp/cursor-skills

# Gemini 既定先 (~/.gemini/skills) へコピー
scripts/sync-agent-skills.sh --agent gemini
```

## ドキュメント

- `docs/README.md`
- `docs/helix-setup.md`
- `docs/yazi-setup.md`
- `docs/docker-setup.md`
- `docs/versions.md`
- `docs/skills-setup.md`

## バージョン更新手順

```bash
# versions.env 更新後に docs を再生成
scripts/render-versions-doc.sh
```

## トラブルシューティング

### ロケール警告が出る

```bash
sudo locale-gen en_US.UTF-8 ja_JP.UTF-8
sudo update-locale LANG=en_US.UTF-8
```

### Nerd Font アイコンが崩れる

Windows Terminal 側で Nerd Font 対応フォント（例: Firple Nerd Font）を選択してください。
