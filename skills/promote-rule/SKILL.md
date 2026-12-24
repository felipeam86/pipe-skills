---
name: promote-rule
description: Propose to turn a lasting principle the user states into a rule, at the correct level, and write it only after the user agrees. Use when the user says "from now on", "always", "never", "add that rule", "record this", or "remember this", or states a principle that outlives the current work.
---

# Promote rule

Propose a rule only for a principle that outlives the current work. A decision for one piece of work goes in its issue or its code, not in a rule file.

Choose the level by scope:

- For every project, use the agent’s user instructions (`~/.codex/AGENTS.md` in Codex, `~/.claude/CLAUDE.md` in Claude Code, User Rules in Cursor).
- For one repository, use the root instructions the active agent loads. Codex and Cursor use `AGENTS.md`. Claude Code uses `CLAUDE.md`. When `CLAUDE.md` imports `AGENTS.md`, put shared rules in `AGENTS.md`.
- For a repeated workflow, use the skill that runs it.

Read the existing rules first. When a rule there already covers the principle, sharpen or replace it instead of adding one.

Propose at most one rule per turn. Give the exact line, where it belongs and why that level fits.

Write only after a yes, in the user's words when they change yours. After a no, do not propose it again in this session. An explicit request to record a rule is the yes.

Write the rule in at most two lines, in the present tense, with its reason, next to the rules it belongs with. If only the user can edit the setting, give them the exact text to paste.
