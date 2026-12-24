---
name: ship
description: Close out a Linear or GitHub issue whose branch is merged or ready to merge. Squash merge, after a merge of the target branch only when GitHub refuses the merge, set the issue to Done, file only the out-of-scope findings that earn an issue, remove the worktree, delete the branch, and refresh the local git state. For a project whose AGENTS.md or CLAUDE.md names where it tracks work. Use when the user says "I merged it", "update my local git", "clean up the worktree", "wrap this up", "close this out", or runs /pipe-skills:ship in such a project.
disable-model-invocation: true
---

# Ship an issue

Resolve this `SKILL.md` through symlinks. Two levels above its directory is `<plugin root>`. Read `<plugin root>/trackers/linear.md`, or `<plugin root>/trackers/github.md` for GitHub Issues, for the project tracker and its operations. Read the branch and the target branch from the user's argument, else from the merge-gate comment on the issue, else from `gh pr view`.

Read the final verdict in the merge-gate comment. When it is not ready, or no merge-gate comment exists, say so in the plan and do not merge without a go from the user.

Update the issue branch in the checkout that holds it. Use the main checkout for the local squash merge on the target and for cleanup.

Report the state and the plan first. Wait for a go before a step that can lose work, an unpushed commit or an uncommitted change, and before you resolve a conflict, because the resolution is code that no reviewer read. Then run the steps that still apply:

1. Merge the target branch into the branch only when GitHub refuses the merge: `gh pr view <n> --json mergeStateStatus` gives `DIRTY`, a conflict, or `BEHIND`, a target that requires an up-to-date branch. Read it again while it is `UNKNOWN`, because GitHub computes it on request. Do not update the branch in any other state, because GitHub squash merges a branch that is behind, and in a protected branch a push after an approval cancels it. Pull the branch first, then merge `origin/<target>` into it and push. Never rebase: a rebase needs a force-push, which deletes the commits that bots or other people pushed to the branch, and the squash merge drops the merge commit anyway. Without a pull request, merge the target only on a conflict.
2. Squash merge: mark a draft pull request ready with `gh pr ready <n>`, then `gh pr merge <n> --squash --subject "<identifier>: <issue title> (#<n>)"`. Without a pull request, `git merge --squash <branch>` and a commit titled `<identifier>: <issue title>` whose body keeps the step messages.
3. Close the issue, and add a comment with the merge commit and the findings that the merge-gate comment lists.
4. File a follow-up issue only for an out-of-scope finding that is a reproduced bug, a broken rule in `AGENTS.md` or `CLAUDE.md`, or a feature of high value. Before you file, add the case to an open issue with the same cause, if there is one. File nothing when the closed issue is itself a follow-up. Start each new issue with `Deferred from the review of <identifier>.` and link it to the closed issue.
5. Keep the main checkout and any checkout managed by the user or host. For a disposable worktree created by this workflow, verify it is clean and all work is preserved. Leave it using the host’s controls when available (ExitWorktree in Claude Code), remove it if it remains and run `git worktree prune`.
6. Leave the local repository equal to the remote: the target branch at `origin/<target>`, and no local branch, remote branch, or stale remote-tracking ref of the shipped branch. Never lose the merge or a commit that it does not hold, and never touch an uncommitted change of the user. Without a remote, delete the local branch and check out the target branch.

Report the merge commit, the closed issue, the issues you filed or added a case to, and what step 6 could not clean, with the reason. Never use `--no-verify`, and never force-push a shared branch.
