---
name: setup
description: Make a project ready for the pipe-skills pipeline on Linear or GitHub Issues. Checks the tracker, the team and its project or initiative, or the GitHub project, its states and its priority, fixes what is missing after the user's go, and writes the tracker line in the project AGENTS.md or CLAUDE.md. Use only when the user runs /pipe-skills:setup or says "set up pipe-skills in this project" or "connect this repository to Linear" or "to a GitHub project".
disable-model-invocation: true
---

# Set up a project

Make the project ready for `pipe-skills:define`, `pipe-skills:implement`, `pipe-skills:ship` and `pipe-skills:autopilot`, and change nothing else. Running it again on a ready project changes nothing.

1. Resolve this `SKILL.md` through symlinks. Two levels above its directory is `<plugin root>`. Read the tracker file, `<plugin root>/trackers/linear.md` or `<plugin root>/trackers/github.md`, and its setup file, `<plugin root>/skills/setup/linear.md` or `<plugin root>/skills/setup/github.md`. Look for the tracker line in the root `AGENTS.md`, then in `CLAUDE.md` if no line was found. Show an existing line and ask whether to keep it. For a new scope, ask whether to use Linear or GitHub Issues, and which team and project or initiative, or which GitHub project and owner, to use. Offer existing options and a new one last.
2. Check the **Requirements** in the setup file, read-only.
3. Report one line per requirement: ready, or missing with the fix. Name what the user must do by hand, and what you can do.
4. After the user's go, run the fixes of the **Setup** section of the setup file. When a state has no option of its own, or the scope changed, the Setup maps every state again as if no map line exists; on keep, the old map line is the default answer. Then check the requirements again.
5. Update the tracker line in place. For a new line, prefer the root `AGENTS.md`, then an existing `CLAUDE.md`. If neither exists, create `AGENTS.md`. Write the map line that the Setup made, if any, in place of the old one. Use the format in the tracker file. Leave the change uncommitted and report it.

End with the state of each requirement and the first command to run, for example `pipe-skills:define`.
