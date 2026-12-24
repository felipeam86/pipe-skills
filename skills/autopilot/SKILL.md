---
name: autopilot
description: Implement and ship Linear or GitHub issues with no stop for the user, one at a time, each in a fresh subagent and its own worktree. Takes only the issues the user names, or with no names the Todo issues of one project that carry the label autopilot, from the highest priority and the oldest. Use only when the user runs /pipe-skills:autopilot or says "implement and ship ABC-123 on your own" or "implement and ship #42 on your own".
disable-model-invocation: true
---

# Implement and ship a queue of issues

You are the orchestrator. You do not read, write, or review code. The project `AGENTS.md`, else its `CLAUDE.md`, names where it tracks work. Resolve this `SKILL.md` through symlinks. Two levels above its directory is `<plugin root>`. Read the tracker file for it, `<plugin root>/trackers/linear.md` or `<plugin root>/trackers/github.md`, and run each operation below as that file says.

## Queue

Use one source of authorization:

- With issue IDs, take only those, in the order given, once each, whatever their labels. An ID that does not resolve stays unresolved.
- Without IDs, take the `Todo` issues that carry the label `autopilot`, in the project that the argument or the project rules name. List them with **List the autopilot queue** in the tracker file. When that needs a project that the argument does not name, list the outcomes and stop.

Freeze the queue at the start. An empty queue authorizes nothing: say that no issue carries the label `autopilot`, and stop. When the listing fails, report the failure and stop. Never add work during the run, such as an issue that gets the label later, a follow-up, or an issue that a retry or a blocker check finds.

Read the target branch (the branch the user is on) and the repository root.

State the queue in one line per issue, with its title and its authorization (named, or the label), then start. For a preview request, stop there and start nothing. `pipe-skills:away` gives no permission to merge. The call of this skill authorizes, for the issues in the queue only, to push, merge, close the issue, and delete the branch and the worktree that the loop made. It does not authorize a version bump, a tag, or a release.

## Run

One issue at a time, because each one merges into the target branch before the next starts. For each issue:

1. Skip it when it is no longer `Todo`, or when it has an open blocker. For an issue from the label, also skip it when its project or its label is lost or cannot be confirmed, and never retry it.
2. When subagents are available, start a fresh subagent on the model of this session with the prompt below, in its own worktree (in Claude Code, the Agent tool with `isolation: "worktree"`), and do not fork, so that it starts clean. Otherwise do the work yourself in this session, in the same order and with the same prompt as your instructions, in a worktree of its own, and start each issue from a clean state.
3. With a subagent, end the turn and wait for its notification. When it ends without its report, ask it for the report.
4. Record its report, and remove its worktree when the harness did not and the work is preserved: the result is `shipped`, or the worktree has no uncommitted change and no commit that a remote branch lacks. Keep any other worktree and name it in the report. After a shipped issue, and before the next issue starts, leave `<root>` as step 6 of `pipe-skills:ship` says in `<plugin root>/skills/ship/SKILL.md`, for the branch of that issue. A worktree that Claude Code made for a subagent is locked: remove it with `git worktree remove -f -f`.

A result other than `shipped` does not stop the loop. When a guard or a tool stops a subagent, start one more subagent for the same issue, unless the authorization was lost or could not be confirmed. When the same failure stops three issues in a row, the failure is in the environment: end the loop. At the end, take the issues skipped for a blocker once more when they have no open blocker now. An issue skipped for its verdict waits for the user.

### Subagent prompt

Fill in the prompt for each issue, with the absolute path of `<plugin root>`, so that a fresh agent reads the same files.

> Implement and ship the issue `<identifier>` of `<root>`, with no stop for the user. It is authorized by `<source>`: the user named it, or it carries the label `autopilot` in `<project>`. The target branch is `<target>`. Read `<plugin root>/skills/implement/SKILL.md` and `<plugin root>/skills/ship/SKILL.md`, and the tracker file `<tracker file>`, and follow them with these changes:
>
> - Before anything else, assess the issue as `<plugin root>/skills/assess/SKILL.md` says, with `origin/<target>` as the reference branch after `git fetch origin`, because your worktree is on a new branch and you do not pull in `<root>`. When the verdict is not `current`, change no file, post no comment, keep the state of the issue, and report `skipped: verdict <verdict>` with the reason and **The code says** of the assessment.
> - Then decide whether the issue is worth its cost. When it is not, change no file, explain why in an issue comment, set the issue to `Backlog` so that no later loop takes it again, and report `skipped: not worth it`.
> - You already run in a worktree. Do not create another worktree: name the branch as the tracker file says, and check it out as the implement skill says.
> - Never ask the user. When the issue leaves a choice open, take the option that changes the least and is easiest to reverse, and record it in an issue comment. Stop only when the issue does not say what to build.
> - Fix the findings in the branch as the implement skill says, and file a new issue only by step 4 of the ship skill. Where the implement skill asks the user after 3 review rounds, stop the loop of reviews and ship.
> - For an issue from the label, confirm the project and the label again with **Confirm the authorization** of the tracker file immediately before the merge. When you cannot confirm them, do not merge: keep the branch, post an issue comment that says so, and report `stopped at merge gate`.
> - Ship without waiting for a go. Never rebase: merge `origin/<target>` into the branch only when GitHub refuses the merge, and push with no force. Mark the pull request ready, watch its checks with one background watcher, and fix a failed check at most three times. Do not remove your worktree, and do not run step 6 of the ship skill: the orchestrator does it in `<root>`.
> - When the environment fails (a login, a registry, a credential), stop and name the command that fixes it.
>
> End with this report and nothing more, at most ten lines: the result (`shipped`, `skipped: verdict <verdict>`, `skipped: not worth it`, `stopped at merge gate`, `stopped before work`, or `stopped by guard`), the reason when it did not ship, the pull request, the merge commit, the decisions you recorded, the issues you filed or added a case to, your branch, and your worktree path.

## Report

Group the issues of the frozen queue by result, with a count for each group: shipped, skipped, and unresolved. Put the stopped and the unattempted issues under unresolved, and say for each one when its authorization was lost or could not be confirmed. For each issue give the result, the pull request and the merge commit, the decisions the subagents recorded, and the issues they filed. For each issue that did not ship, give the reason and the repair you propose. For an issue skipped for its verdict, give the verdict and the evidence, and propose `/pipe-skills:sweep <identifier>`. When the queue was empty, name the label `autopilot`, because a user who expects the old behavior sees an empty queue. Report what the cleanup of `<root>` could not clean.
