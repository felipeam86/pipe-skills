---
name: implement
description: Implement a Linear or GitHub issue in validated commits, review it and stop at the merge gate. Use when the user says "implement issue ABC-123", "work on ABC-123", "build this issue", or runs /pipe-skills:implement.
disable-model-invocation: false
---

# Implement an issue

The issue is the specification. Resolve this `SKILL.md` through symlinks. Two levels above its directory is `<plugin root>`. Read `<plugin root>/trackers/linear.md`, or `<plugin root>/trackers/github.md` for GitHub Issues, for the project tracker and its operations.

## Set up

- Read the issue, its comments and every `AGENTS.md` and `CLAUDE.md` that governs the change. Use the branch name from the tracker.
- Take the target from the user, the issue branch’s pull request or the recorded target of a previous run, in that order. For new work use the starting branch if no target was given. Resolve an unclear target before switching branches.
- Use the checkout specified by the user or project. Otherwise reuse a checkout dedicated to this issue, including a managed worktree. If neither applies, create a worktree named as the tracker file says, using the host’s worktree tool (EnterWorktree in Claude Code) or `git worktree add --detach` outside the repository working tree.
- Fetch `origin` when present. Switch to the local issue branch and fast-forward it from its remote branch when possible. If the local branch is missing, create it from the remote issue branch or, for new work, from `origin/<target>` (`<target>` without a remote). Preserve local work and commits, keep unrelated edits out of commits and resolve any divergence before pushing. Set the issue to `In Progress`.
- With a GitHub remote, push each commit of the run, a step or a fix, so that the reviewer, the merge, and a later run see it. After the first push, when the branch has no pull request, open a draft pull request whose title starts with the issue identifier, because GitHub refuses a pull request with no commit, and link it to the issue. Without a remote, the issue holds the record.

## Work in steps

Build the simplest change that meets the success criteria, at the weight that the Business impact gives, because each guard you add is more to review, and more to maintain. Follow the decisions the issue records, and choose the rest of the method yourself.

For each step: implement it, validate it by the rule of the repository, and commit it with a message that starts with the issue identifier and says what the validation found.

When a discovery changes the plan, rewrite the issue description and the pull request description to the current proposal with the `pipe-skills:final-state` skill, and put the change and its reason in an issue comment.

## Review

Review the current commit with `pipe-skills:review`. When delegation is available, start a fresh reviewer on the most capable available model without inheriting the conversation. Give it only the absolute path of `<plugin root>/skills/review/SKILL.md`, the issue identifier, commit SHA and either the pull request number or the checkout path, branch and target. Otherwise review in this session using only the diff, issue and project rules.

You decide what this branch fixes. Fix every blocker, and each in-scope finding that is worth its cost at the weight of the issue. Do not fix out-of-scope findings: keep them for the merge-gate comment. Drop a finding you disagree with, and say why in one line. Commit fixes and repeat the review on the new commit, using the same delegation rule.

When findings come back in one area after a fix, stop adding guards there: question the method, and change it or ask the user, because each new guard brings a new finding.

The loop ends when no blocker is left and no remaining finding is worth another round. After 3 rounds, stop and ask the user, because by then the problem is in the method or in the specification.

## Merge gate

Do not merge. Set the issue to `In Review`, and add a comment with the branch, the target branch, the reviewed commit SHA, the final verdict, the out-of-scope findings, and the in-scope findings you did not fix with their reason. Report the verdict first, what you built, what the validation showed, and whether a fresh reviewer or the implementing session reviewed the last commit.
