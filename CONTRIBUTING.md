# Testing pipe-skills

## Test a branch

Use the [installation commands](README.md#install) with the branch you want to test. Append `#<branch>` to the repository name in Claude Code, or add `--ref <branch>` in Codex or `--git-ref <branch>` in Cursor to the marketplace command.

Claude Code keys an install by the `version` in `.claude-plugin/plugin.json`, so `/plugin update` installs a new commit only after that version changes. A merge without a release does not reach existing installs. See `.agents/skills/release/SKILL.md` for the version rule.

## Test a change from a local clone

Run these commands at the root of your clone. Keep one copy of the plugin enabled in each agent.

| Agent | Load the local plugin | After an edit |
|---|---|---|
| Claude Code | Start `claude --plugin-dir "$PWD"`. | Run `/reload-plugins`. |
| Codex | Run `codex plugin marketplace add "$PWD"`, then `codex plugin add pipe-skills@pipe-skills`. | Repeat `codex plugin add pipe-skills@pipe-skills` and start a new chat. |
| Cursor CLI | Start `cursor-agent --plugin-dir "$PWD"`. | Restart with the same command. |

In Codex, check `codex plugin marketplace list` first. If `pipe-skills` points elsewhere, remove that source with `codex plugin marketplace remove pipe-skills` before adding the clone.

In the Cursor editor, enable local plugin imports and disable any marketplace or Claude Code copy of `pipe-skills` in **Customize** (Cursor also loads `~/.claude/plugins/cache`). Copy the plugin into its own directory, then run **Developer: Reload Window**. Repeat the copy and reload after each edit.

```sh
dest="$HOME/.cursor/plugins/local/pipe-skills"
mkdir -p "$dest"
rsync -a --delete .cursor-plugin skills trackers "$dest/"
```

## Release

The owner releases with the `release` skill, see `AGENTS.md`.
