---
name: release
description: Release a version of pipe-skills. Set the version in every manifest, rename the Unreleased section of the changelog, make the release commit on main, tag it, and create the GitHub release. Only the owner starts it, with /release X.Y.Z.
disable-model-invocation: true
---

# Release a version of pipe-skills

Only the owner starts this skill, and the start is the owner's go to set the version `X.Y.Z`, to make the release commit, to tag it, and to publish it. There is no `develop` branch and no back-merge: a release uses only `main` and signed tags `X.Y.Z`.

Report the state and the plan first, and wait for a go: the tags, the commits on `main` since the last tag, and the `## [Unreleased]` section of `CHANGELOG.md`. Then run the steps that apply.

## Why the manifests hold no version before the first release

Claude Code keys an install by `version`, so an update reaches other installs only when the version changes. A release that keeps the old version does not reach them. Until the first release, the manifests hold no version, so each commit of `main` is a new install. This skill is the only place that sets a version.

## 1. Check the docs

The README states what ships. Fix a gap through its own issue before the release.

## 2. Make the release commit

On `main`, up to date with `origin/main`, make one commit `chore: release X.Y.Z` that:

- sets `version` to `X.Y.Z` in `.claude-plugin/plugin.json`, `.codex-plugin/plugin.json` and `.cursor-plugin/plugin.json`. The three must be equal.
- renames `## [Unreleased]` to `## [X.Y.Z] - YYYY-MM-DD`, keeps its text and its migration notes, and adds only what the commits since the last tag give and it lacks.

It changes nothing else. A change that needs a skill edit goes through its own issue first.

## 3. Tag and publish

After the owner's go, push `main`, make a signed tag `X.Y.Z` on the release commit, push it, and create the GitHub release `X.Y.Z` with the `X.Y.Z` section of `CHANGELOG.md` as its notes. No CI tags or publishes this repository.

## 4. Report

Report the commit, the tag, and the GitHub release. Name what is left to the owner, such as an install of the release in each agent. Never touch an uncommitted change of the owner, and never force-push.
