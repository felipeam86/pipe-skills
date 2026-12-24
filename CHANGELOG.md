# Changelog

## [Unreleased]

### Changed

- `prd` is now `define`. It keeps its drafting, approval, filing, update and close behavior.
- `autonomous-loop` is now `autopilot`. With issue IDs, it takes only those IDs. With no IDs, it takes only the `Todo` issues of one project that carry the label `autopilot`, and an empty queue does nothing. For a label-authorized issue, it confirms the project and the label again before the merge, and leaves the issue unmerged when it cannot. It reports the issues as shipped, skipped and unresolved.
- `away` gives no permission to merge: for that, use `autopilot`.
- `implement` takes its target from the user, the pull request, the earlier run or the starting branch, reuses an existing checkout, never resets a branch that has local work, and names the reviewed commit in the reviewer prompt and in the merge-gate comment.
- `ship` updates the branch with a merge only when GitHub refuses the merge, never a rebase, and removes only a worktree that the workflow made.
- The plugin runs in Claude Code, Codex and Cursor: one `skills/` directory, one manifest for each agent, and a marketplace for each agent. A skill finds the plugin files from its real path, uses a sequential review when the agent has no subagents, and reads the tracker line from `AGENTS.md`, then `CLAUDE.md`. The shared rules are in `AGENTS.md`.
- The statechart model has the invariant `OnlyAuthorizedWorkRunsOnAutopilot`, and both README charts use the new names.

### Added

- `CHANGELOG.md`, `CONTRIBUTING.md` with the way to test a branch or a clone in each agent, and the repository skill `release`, which the plugin does not ship.

### Migration from the last state before these changes

- Run `/pipe-skills:define` in place of `/pipe-skills:prd`.
- Run `/pipe-skills:autopilot` in place of `/pipe-skills:autonomous-loop`.
- A run with no IDs no longer takes every `Todo` issue. Add the label `autopilot` to each issue that you let it implement and merge, or name the issues in the command.
