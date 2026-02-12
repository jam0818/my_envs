# Agent Skills Layout

`agents/skills` は、複数エージェントで使い回すための skills カタログです。

## Directory

- `shared/`: 再利用可能な共通 skills 本体
- `manifests/`: エージェント別の同期対象一覧
  - `codex.txt`
  - `claude.txt`
  - `cursor.txt`
  - `gemini.txt`

## Sync

```bash
# Codex 既定先 (~/.codex/skills/local) へコピー
scripts/sync-agent-skills.sh --agent codex

# Claude 既定先 (~/.claude/skills) へシンボリックリンク
scripts/sync-agent-skills.sh --agent claude --mode link

# カスタム出力先
scripts/sync-agent-skills.sh --agent cursor --dest /tmp/cursor-skills

# Gemini 既定先 (~/.gemini/skills) へコピー
scripts/sync-agent-skills.sh --agent gemini
```

## Notes

- `shared/` を唯一のソースとして扱います。
- エージェント固有の差分が必要な場合は `manifests/<agent>.txt` を分けて管理します。
- `--clean` を使うと、manifest にない skill を出力先から削除します。
