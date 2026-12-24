---
name: define
description: Create an outcome, or an issue that is the specification for its own implementation, or update one after the plan changes, in Linear or GitHub Issues. For a project whose AGENTS.md or CLAUDE.md names where it tracks work. Use when the user says "create an issue for this effort", "push this as an issue", "update issue ABC-123", "update issue #42", "track this in an issue", or runs /pipe-skills:define in such a project.
disable-model-invocation: false
---

# Define an issue

An issue is the specification for its implementation: the design and the plan live in the issue, not in a document in the repository.

The project `AGENTS.md`, else its `CLAUDE.md`, names where it tracks work. Resolve this `SKILL.md` through symlinks. Two levels above its directory is `<plugin root>`. Read the tracker file for it, `<plugin root>/trackers/linear.md` or `<plugin root>/trackers/github.md`, and run each operation below as that file says. If neither file names a tracker, stop and offer `/pipe-skills:setup`.

An outcome holds issues, and the tracker file says what an outcome is. Order issues with "blocked by" relations. Link issues as children of a parent issue only when the group is itself a piece of work with its own success criteria, with the parent link of the tracker file.

## Draft first

Show the draft before you file. Read the outcomes with their descriptions, put each issue in the outcome whose goal it serves, and name that outcome in the draft with a one-line reason. Propose a new outcome only for a goal that no outcome covers, with its own success criteria and more than one issue. Ask the user when two outcomes fit, when none fits, or when the work covers more than one. List each open decision with the options and your recommendation, and ask whether the scope is complete. File only after the user's go.

## Outcome

Sections: **Description** (one line), **Goal**, **Business impact**, **Success criteria**, **Risks**. Set the target date. Its issues are its plan.

## Issue

The case, written when the issue is planned: **Description** (one line), **Goal**, **Business impact**, **Success criteria** (how you prove it), **Risks**.

The issue says what the work must achieve and what it is worth, not how to build it. The **Business impact** gives the weight of the work: what it costs today, how often, and for whom, because `implement` sizes the change and `review` sizes its bar from it. The **Success criteria** say what done looks like. Name a method, a plan, or a list of edge cases only when the user decided it, and mark it as decided, because each prescribed guard is more for the implementer to build and for the reviewer to attack.

The design, added when the work starts: **State** (what exists today), **Options** (when there is more than one path), **Plan** (only the steps the user decided, in order), **Context** (the decisions and what else a reader needs).

Drop a section that holds nothing. File the issue in its outcome, assigned to the user, in state `Todo`, with its priority and its "blocked by" relations, so that `pipe-skills:autopilot` takes the issues in the correct order. Leave the label `autopilot` to the user: it is the authorization to merge unattended, and only the user gives it. Give the identifier and the URL, and offer to run `pipe-skills:implement`.

## Update

When the plan changes, rewrite the description to the current proposal only, with `pipe-skills:final-state`, and add a comment with the change and its reason. When the issue serves another outcome, move it there after the user's go, and say why in the same comment.

## Close

`/pipe-skills:ship` closes the issue after the merge. To close it by hand, first ask the user: "do you think we are ready to close this issue?"

Write each paragraph or bullet as one line, with real newlines, not `\n` escapes.
