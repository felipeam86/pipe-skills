---
name: autopilot
description: Implement and ship only the Linear or GitHub issues you name, or with no IDs, the project’s Todo issues labeled autopilot. Runs unattended and can merge. Use only when the user invokes /pipe-skills:autopilot.
disable-model-invocation: true
---

# Implement and ship a queue of issues

Resolve this `SKILL.md` through symlinks. Two levels above its directory is `<plugin root>`. Read `<plugin root>/trackers/linear.md`, or `<plugin root>/trackers/github.md` for GitHub Issues, for the project tracker and its operations.

## Queue

Use exactly one source of authorization:

- With issue IDs, take only those IDs in the given order, once each, regardless of label. An unresolved ID stays unresolved.
- Without IDs, take the `Todo` issues that carry the label `autopilot` in the named project or the one in the tracker line. List them with **List the autopilot queue** in the tracker file. For an initiative without a named project, list the outcomes and stop.

Freeze those IDs at the start. An empty queue authorizes nothing. If selection fails, report the failure and stop. Never add work during retries or blocker checks, including newly labeled issues and follow-ups.

Read the target branch (the branch the user is on) and the repository root.

Show each ID, title and authorization source before starting. For a preview request, stop there. `pipe-skills:away` prepares unattended work within existing permissions. Running `pipe-skills:autopilot` authorizes push, merge, issue closure and branch and worktree cleanup only for the frozen IDs. It does not authorize a version bump, a tag, or a release.

## Run

One issue at a time, because each one merges into the target branch before the next starts. For each issue:

1. Before starting an issue, including a blocker revisit, skip it if it is no longer `Todo` or has an open blocker. For label selection, confirm project and label before starting. Skip if either is lost or uncertain.
2. Follow the checkout rules in `<plugin root>/skills/implement/SKILL.md`. Use a dedicated checkout per issue unless the user or project specifies one. In Claude Code, let the Agent tool create a new worktree with `isolation: "worktree"` when one is needed.
3. When delegation is available, give the prompt below to a fresh subagent on this session’s model without inheriting the conversation. Leave the code and review to it. Wait for its report and request it if missing. Otherwise follow the prompt yourself.
4. Record the report. Clean up disposable worktrees as step 5 of `<plugin root>/skills/ship/SKILL.md` says, unlocking those created by the Claude Code Agent tool first. Preserve all unfinished work. For shipped issues also run step 6 before the next issue.

A result other than `shipped` does not stop the loop. Never retry lost or uncertain authorization. If another guard or tool stops an attempt, retry once with the same checkout rules and a fresh subagent when available. End the loop if the same failure stops three issues in a row. At the end, revisit issues skipped for blockers once if their blockers are closed. An issue skipped for its verdict waits for the user.

### Issue prompt

Fill in the issue, authorization source (explicit ID or label and project), checkout and target. Use the absolute path of `<plugin root>` so a fresh agent can read the same files. When the host creates the checkout at launch, specify the assigned worktree as the checkout.

> Implement and ship `<identifier>` in `<checkout>` against `<target>` without stopping for the user. Read `<plugin root>/skills/implement/SKILL.md`, `<plugin root>/skills/ship/SKILL.md` and the tracker file, `<plugin root>/trackers/linear.md` or `<plugin root>/trackers/github.md`. Follow them with these changes.
>
> - Work only on this ID, authorized by `<source>`. For label authorization, verify the project and `autopilot` label again immediately before merge. When either cannot be confirmed, do not merge: keep the branch, post an issue comment that says so, and report `stopped at merge gate`.
> - First follow `<plugin root>/skills/assess/SKILL.md` against `origin/<target>` after `git fetch origin`, or `<target>` without a remote. Skip the pull. When the verdict is not `current`, change no file, post no comment, keep the state of the issue, and report `skipped: verdict <verdict>` with the reason and **The code says** of the assessment.
> - Then decide whether the issue is worth its cost. When it is not, change no file, explain why in an issue comment, set the issue to `Backlog` so that no later loop takes it again, and report `skipped: not worth it`.
> - Use the assigned checkout for `pipe-skills:implement`.
> - Never ask the user. When the issue leaves a choice open, take the option that changes the least and is easiest to reverse, and record it in an issue comment. Stop only when the issue does not say what to build.
> - Fix findings as `pipe-skills:implement` says. After three rounds, end review and ship. Only step 4 of `pipe-skills:ship` can file an issue.
> - Ship without waiting for a go. Follow step 1 of `pipe-skills:ship` for branch updates. When there is a pull request, mark it ready, use one watcher for its checks and fix a failed check at most three times. Leave steps 5 and 6 to the loop.
> - When the environment fails (a login, a registry, a credential), stop and name the command that fixes it.
>
> End with this report and nothing more, at most ten lines: the result (`shipped`, `skipped: verdict <verdict>`, `skipped: not worth it`, `stopped at merge gate`, `stopped before work`, or `stopped by guard`), the reason when it did not ship, the pull request, the merge commit, the decisions you recorded, the issues you filed or added a case to, your branch, and your checkout path.

## Report

Group the frozen IDs by final result with counts for shipped, skipped and unresolved. Include stopped and unattempted issues under unresolved. For each issue, report the result, pull request, merge commit, decisions, issues filed and any cleanup left. For unfinished work give the reason and proposed repair. For a skipped verdict include the verdict and evidence and suggest `pipe-skills:sweep <identifier>`.
