---
name: release
description: Close a version that has release candidates. Validate the last candidate, cut the release branch, make the release commit, merge it into the default branch through a pull request, bring the release back into the development branch, and clean up. For a project whose CLAUDE.md or AGENTS.md says how it releases. Use when the owner says "release 1.4.0", "cut the final release", "close this version", or runs /pipe-skills:release.
disable-model-invocation: true
---

# Release a version

Only the owner of the project starts this skill, and the start is the owner's go to set the final version, to make the release commit, and to merge the release. Everywhere else, the rule that an agent never bumps a version and never cuts a tag still holds. A candidate is the owner's to cut, unless the owner tells you to cut it.

Read how the project releases from its `CLAUDE.md` or `AGENTS.md`: the development branch and the default branch, the files that hold the version, the changelog, the validation of a candidate, what CI does on a merge into the default branch, and the rules of branch protection and of protected files. When the project does not state a value that you need, ask the owner, and propose to add it to the project file.

Report the state and the plan first, and wait for a go: the tags, the version in the project file, the changes on the development branch that no candidate holds, and any commit on the default branch that the development branch does not hold. Then run the steps that apply:

1. **Validate the candidate.** The release ships a candidate that passed the validation of the project. When the development branch holds a change that the last candidate does not, the owner cuts a new candidate first. Run the validation on real compute, with the package of the candidate, and keep the result for the pull request.
2. **Check the docs.** The changelog section of the version and the reference documents state the code that ships, with `pipe-skills:final-state`. The migration notes are against the last final release, and the sections of released versions stay as they were released. A fix goes into the development branch before the candidate is cut.
3. **Cut the release branch** from the validated candidate commit, with the name that the project uses. The release commit sets the final version in every file that holds it and the release date in the changelog, and changes nothing else.
4. **Open the pull request** into the default branch. Give the changes since the last final release, what a consumer must change, the result of the validation, and what is not proved. When the default branch needs an approval after the last push, push everything before you ask for the review. A fix that the review finds goes on the release branch only when it changes no code that ships, such as a document or the release commit. A code fix goes into the development branch and a new candidate, as in step 1, so that the release ships only validated code.
5. **Merge** after the owner's go, with the merge method of the project. Check that CI made what the project says it makes, such as the tag, the release notes and the published package. Never push the tag of a final release by hand.
6. **Bring the release back** into the development branch, so that the next release shows only its own changes. When the development branch has no commit after the base of the release branch, the merge takes the tree of the default branch. When it has moved, the merge keeps the tree of the development branch with the `ours` strategy, never the `-X ours` option, which can bring back files that the development branch removed. Then bring each fix of the release branch across by hand. Before you push, check that the merge keeps every file that the default branch protects, such as a workflow that only another team may write.
7. **Clean up.** Delete the release branch and the worktree, and leave the local default and development branches equal to the remote. Never lose a commit, and never touch an uncommitted change of the owner.

Report the merge commit, the tag, the release notes, the published package, and the merge into the development branch. Then name what is left to the owner, such as a consumer that pins the new version. Never use `--no-verify`, and never force-push a shared branch.
