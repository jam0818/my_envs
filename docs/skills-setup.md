# Agent Skills 運用ガイド

## 目的

`skills` をエージェントごとに重複管理せず、`shared` を単一ソースとして再利用するための運用手順です。

## 構成

```text
agents/skills/
├── shared/      # 共通 skills 本体
└── manifests/   # エージェント別の同期対象
```

## manifest の書き方

`agents/skills/manifests/<agent>.txt` に、`shared` 配下のディレクトリ名を 1 行ずつ記述します。

```text
# comments allowed
dev-env-maintainer
repo-reviewer
```

## 同期コマンド

```bash
# Codex にコピー
scripts/sync-agent-skills.sh --agent codex

# Claude にシンボリックリンク
scripts/sync-agent-skills.sh --agent claude --mode link

# Cursor に出力先指定でコピー
scripts/sync-agent-skills.sh --agent cursor --dest /tmp/cursor-skills

# Gemini にコピー
scripts/sync-agent-skills.sh --agent gemini
```

### 既定出力先

- codex: `~/.codex/skills/local`
- claude: `~/.claude/skills`
- cursor: `~/.cursor/skills`
- gemini: `~/.gemini/skills`

## 追加・変更フロー

1. `agents/skills/shared/<new-skill>/SKILL.md` を追加
2. 対象エージェントの manifest に skill 名を追記
3. `scripts/sync-agent-skills.sh --agent <agent>` で反映

## 安全運用

- 本番運用前は `--dry-run` を使って差分確認
- 管理対象外を削除したい場合のみ `--clean` を明示的に使用
