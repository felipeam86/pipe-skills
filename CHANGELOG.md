# Changelog

## [0.1.0] - 2026-12-24

### Changed

- `prd` is now `define`. It keeps its drafting, approval, filing, update and close behavior.
- `autonomous-loop` is now `autopilot`. With issue IDs, it takes only those IDs, with or without a label. With no IDs, it takes only the `Todo` issues of one project that carry the label `autopilot`, and an empty queue does nothing. For a label-authorized issue, it confirms the project and the label again before the merge, and it leaves the issue unmerged when it cannot confirm them.
- The `autopilot` report groups the issues as shipped, skipped and unresolved.
- The README walks through one outcome from `/define` to `/ship`, and gives a table that maps a goal to the skill to learn next. The contributor setup moves to `CONTRIBUTING.md`.

### Migration from the last state before these changes

- Run `/pipe-skills:define` in place of `/pipe-skills:prd`.
- Run `/pipe-skills:autopilot` in place of `/pipe-skills:autonomous-loop`.
- A run with no IDs no longer takes every `Todo` issue. Add the label `autopilot` to each issue that you let it implement and merge, or name the issues in the command.
