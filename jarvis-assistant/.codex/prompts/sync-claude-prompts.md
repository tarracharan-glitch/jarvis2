# 🔄 Sync Claude Commands → Codex Prompts

Keep `.codex/prompts/` in sync with `.claude/commands/`.
Also sync:
- `CLAUDE.md` → `AGENTS.md` with `Claude Code` rewritten to `Codex CLI`
- `.claude/skills/` → `.codex/skills/` (rsync with delete)
- Excludes (maintained in script): `c-create-command.md`

## Run

```bash
bash .codex/prompts/sync-claude-to-codex-prompts.sh
```

## Options

```bash
# Preview changes
bash .codex/prompts/sync-claude-to-codex-prompts.sh --dry-run

# Only create missing prompts; never overwrite existing files
bash .codex/prompts/sync-claude-to-codex-prompts.sh --no-overwrite
```
