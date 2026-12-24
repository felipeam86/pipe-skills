---
name: implement
description: Implement a Linear or GitHub issue end to end. Sets up the worktree and branch, works in committed steps, keeps the issue at its final state, reviews with a fresh reviewer until no finding is worth another round, and stops at the merge gate. For a project whose AGENTS.md or CLAUDE.md names where it tracks work. Use when the user says "implement issue ABC-123", "implement issue #42", "work on ABC-123", "build this issue", or runs /pipe-skills:implement in such a project.
disable-model-invocation: false
---

# Implement an issue

The issue is the specification. The project `AGENTS.md`, else its `CLAUDE.md`, names where it tracks work. Resolve this `SKILL.md` through symlinks. Two levels above its directory is `<plugin root>`. Read the tracker file for it, `<plugin root>/trackers/linear.md` or `<plugin root>/trackers/github.md`, and run each operation below as that file says.

## Set up

- Read the issue with its comments, and every `AGENTS.md` and `CLAUDE.md` that governs the files it touches.
- Take the target branch from the user, else from the pull request of the issue branch, else from the target that an earlier run recorded, else for new work from the branch the user is on. Resolve an unclear target before you switch branches.
- Use the checkout that the user or the project names. Else reuse a checkout that already exists for this issue, including a managed worktree. Else create a worktree named as the tracker file says, with the worktree tool of the host (in Claude Code, EnterWorktree with that name as its `name`), or with `git worktree add` outside the working tree.
- Name the branch and run `git fetch origin`. Switch to the local issue branch and fast-forward it from its remote branch when it can. When the local branch does not exist, create it from the remote issue branch, or for new work from `origin/<target>`, or from `<target>` without a remote. Never reset a branch that holds local commits or uncommitted changes: keep them, keep unrelated edits out of the commits, and resolve a divergence before you push. Set the issue to `In Progress`.
- With a GitHub remote, push each commit of the run, a step or a fix, so that the reviewer, the merge, and a later run see it. After the first push, when the branch has no pull request, open a draft pull request whose title starts with the issue identifier, because GitHub refuses a pull request with no commit, and link it to the issue. Without a remote, the issue holds the record.

## Work in steps

Build the simplest change that meets the success criteria, at the weight that the Business impact gives, because each guard you add is more to review, and more to maintain. Follow the decisions the issue records, and choose the rest of the method yourself.

For each step: implement it, validate it by the rule of the repository, and commit it with a message that starts with the issue identifier and says what the validation found.

When a discovery changes the plan, rewrite the issue description and the pull request description to the current proposal with the `pipe-skills:final-state` skill, and put the change and its reason in an issue comment.

## Review

Review the current commit with `pipe-skills:review`, in one of two ways. When subagents are available, start a fresh reviewer on the most capable model you have, and give it the absolute path of `<plugin root>/skills/review/SKILL.md`, the issue identifier, the commit SHA to review, and the pull request number, or the worktree path, the branch and the target branch, and nothing more: no account of your work and no earlier findings, so that it judges the change as it is. Otherwise review in this session, from the diff, the issue and the project rules only, and say in the report that the review was not fresh, because it is weaker.

You decide what this branch fixes. Fix every blocker, and each in-scope finding that is worth its cost at the weight of the issue. Do not fix out-of-scope findings: keep them for the merge-gate comment. Drop a finding you disagree with, and say why in one line. Commit the fixes and review the new commit the same way.

When findings come back in one area after a fix, stop adding guards there: question the method, and change it or ask the user, because each new guard brings a new finding.

The loop ends when no blocker is left and no remaining finding is worth another round. After 3 rounds, stop and ask the user, because by then the problem is in the method or in the specification.

## Merge gate

Do not merge. Set the issue to `In Review`, and add a comment with the branch, the target branch, the SHA of the reviewed commit, the final verdict, the out-of-scope findings, and the in-scope findings you did not fix with their reason. Report the verdict first, what you built, what the validation showed, and whether a fresh reviewer or this session read the last commit.
