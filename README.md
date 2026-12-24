# pipe-skills

A plugin for Claude Code, Codex and Cursor that runs a spec-to-ship pipeline on Linear or on GitHub Issues. An issue is the specification. Claude implements it in validated, committed steps, has a fresh reviewer check the work (a review in the same session when the agent has no subagents) until no finding is worth another round, and stops at the merge gate. When you are ready, Claude squash-merges the work and closes the issue. It can also work through a whole `Todo` queue on its own, one issue after another.

The plugin also has the working-style skills that the pipeline relies on: give an opinion without changing anything, interview you for a spec, keep documents at their final state, turn corrections into lasting rules, and prepare work that Claude does alone while you are away.

## One example

Say a nightly job exports the orders of the day to a CSV file. Finance says that orders at exactly midnight are missing. Here is how one issue goes from idea to merge. First [install](#install) the plugin and run `setup` in the project: see [Setup](#setup). The commands below use the Claude Code names.

1. Run `/pipe-skills:define file an issue: the daily export must include every order of the day`. Check the draft, and give your go. The issue states the acceptance check: the row count of the export equals the row count of the orders table for that day.
2. Run `/pipe-skills:implement #42`, with your issue number. Claude builds the fix in steps, and runs the check after each step. This is what the check shows for one day:

   | Orders | In the table | First export | After the fix |
   |---|---:|---:|---:|
   | Between 00:00:01 and 23:59:59 | 1,204 | 1,204 | 1,204 |
   | At exactly 00:00:00 | 3 | **0** | 3 |
   | Total | 1,207 | **1,204** | 1,207 |

   The check fails on the first run. Claude finds that the query uses `created_at > start` and drops the orders at the start of the day. It changes the condition to `>=`, runs the check again, and it passes.
3. A fresh reviewer reads the change. When no finding is worth another round, Claude stops at the merge gate and shows you the diff and the passing check.
4. Run `/pipe-skills:ship #42` when you accept the change. Claude squash-merges and closes the issue.

Write the acceptance check into the issue before you start: it lets Claude find and fix its own mistakes with no wait for you.

## Which skill to use

| You want to | Use |
|---|---|
| Get an opinion and change nothing | `advise` |
| Write a specification with Claude's questions | `interview` |
| Understand a subject, or prepare a decision | `walkthrough` |
| Turn an idea into an issue | `define` |
| Check that an old issue still matches the code | `assess`, or `sweep` for all of them |
| Build one issue and keep the merge for yourself | `implement`, then `ship` |
| Review a pull request or a branch | `review` |
| Let Claude build and merge a queue with no stop | `autopilot` |
| Leave Claude to work alone for hours | `away` |
| Keep a document at its final state | `final-state` |
| Make a correction a lasting rule | `promote-rule` |

## Who decides to merge

- With `implement`, you decide. Claude stops at the merge gate, and you run `ship` when you accept the change. Use it for work that is hard to undo.
- With `autopilot`, Claude decides. It takes only the issues you name by ID, or with no IDs the `Todo` issues that carry the label `autopilot`. It merges each one with no stop for you, so use it for low-risk work. Before a merge that rests on the label, it confirms the label again.

## Install

Claude Code:

```text
/plugin marketplace add felipeam86/pipe-skills
/plugin install pipe-skills@pipe-skills
```

Codex:

```sh
codex plugin marketplace add felipeam86/pipe-skills
codex plugin add pipe-skills@pipe-skills
```

Cursor:

```sh
cursor-agent plugin marketplace add https://github.com/felipeam86/pipe-skills
```

Then install `pipe-skills` from the marketplace in **Customize**.

Start a skill with `/pipe-skills:<skill>` in Claude Code, `$<skill>` in Codex, and `/<skill>` in Cursor. The examples below use the Claude Code form. In Cursor, `/review` collides with the built-in review command: choose `/review` from `pipe-skills`.

## Setup

Run `setup` in the project. It asks for Linear or GitHub Issues, checks what the tracker needs, fixes what it can after your go, and writes the line that names where the work lives, in the project `AGENTS.md` or `CLAUDE.md`. On Linear, that line names one project, or one initiative whose projects are the outcomes of the work. Both trackers use the `gh` CLI when the repository has a GitHub remote.

## Session names

When you type `implement`, `assess`, `review`, `ship`, or `define` with an issue, a hook of the plugin names the session `/<skill> <ISSUE-N> - <Issue title>`, for example `/assess GH-12 - Add the away skill to prepare work that Claude does alone while the user is away`. The hook needs `python3`. For a Linear issue, it reads the title with the key in the `LINEAR_API_KEY` environment variable, and without a key the name is `/<skill> <ISSUE-N>`. A skill that Claude starts by itself, such as each issue of `autopilot`, does not rename the session, because Claude Code fires the hook only on a prompt that you type.

## Skills

The table uses the Claude Code command names. Two skills changed their names: see the [changelog](CHANGELOG.md).

The pipeline:

| Skill | What it does | Example |
|---|---|---|
| `setup` | Makes a project ready: the tracker line in `AGENTS.md` or `CLAUDE.md`, and the team with its project or initiative, or the GitHub project, with its states and priority. | `/pipe-skills:setup` |
| `define` | Files an issue that is the specification of its own implementation in the outcome it serves, or a new outcome, or updates one after the plan changes. | `/pipe-skills:define file an issue for the CSV export we just discussed` |
| `assess` | Judges whether one `Backlog` or `Todo` issue still matches the code and its goal, and gives a verdict with the evidence. It changes nothing: after your go, the session applies the verdict and posts the review comment. | `/pipe-skills:assess #42` |
| `implement` | Implements one issue in a worktree, commits each validated step, reviews with fresh reviewers until no finding is worth another round, and stops at the merge gate. | `/pipe-skills:implement ACM-42` or `/pipe-skills:implement #42` |
| `review` | Reviews a pull request or a branch, and gives a merge verdict first. | `/pipe-skills:review 118` |
| `ship` | Squash-merges, updates the branch with a merge only when GitHub refuses the merge, closes the issue, files only the follow-ups that earn an issue, and removes only the worktree and the branch that the workflow made. | `/pipe-skills:ship ACM-42` |
| `sweep` | Runs `assess` on every `Backlog` and `Todo` issue, or on the issues you name, reports the verdicts, and applies only the ones you approve: a review comment, a rewrite, a close, or a cancel. | `/pipe-skills:sweep` or `/pipe-skills:sweep #42` |
| `autopilot` | Implements and ships the issues you name, or with no names the `Todo` issues of one project that have the label `autopilot`, with no stop for you, from the highest priority, one fresh subagent per issue. It fixes the queue at the start, and shows it without a start when you ask for a preview. Before each merge it confirms the project and the label again, and leaves the issue unmerged when it cannot. It skips an issue that `assess` finds not current, and changes nothing on it. It reports the issues as shipped, skipped and unresolved. | `/pipe-skills:autopilot` or `/pipe-skills:autopilot #42 #43` |

Working style:

| Skill | What it does | Example |
|---|---|---|
| `advise` | Gives an opinion or a plan, and changes no file. | `/pipe-skills:advise is this cache layer worth it?` |
| `walkthrough` | Builds one interactive HTML report that explains a subject or prepares a decision, with hovers, progressive disclosure, and a reply that you paste back into the session. | `/pipe-skills:walkthrough the options for the cache layer` |
| `interview` | Interviews you in depth to write a specification. | `/pipe-skills:interview the onboarding redesign` |
| `final-state` | Edits a document, an issue, or a comment so that it states only the settled decision, removes traces of previous ones, and keeps the rationale. | `/pipe-skills:final-state docs/design.md` |
| `promote-rule` | Turns a correction you just made into a durable rule, at the level it governs. | `/pipe-skills:promote-rule` |
| `away` | Gives no permission to merge: for that, use `autopilot`. Before you leave Claude to work alone for hours, proves each access the work needs, asks all its questions at once, and tells you when you can go. | `/pipe-skills:away migrate the app tonight; I can't answer questions` |

## How the skills fit together

One piece of work moves through the states of its issue in the tracker. Each arrow names who acts, and the skill when one runs. `setup` is not on the charts, because it runs once before the first issue, and `promote-rule` and `away` are not on them, because each can run at any time: `promote-rule` when you correct Claude, and `away` before any work you leave to Claude. The model behind the charts, and the rules that TLC checks on it, are in `docs/statecharts`.

Colors: purple = talk, blue = specify, orange = build, yellow = review, teal = ship, tan = sweep.

### The main workflow

The path that you drive by hand, with the main skills: from an idea to an issue, then to a merge.

```mermaid
---
title: "The main workflow, by hand"
---
stateDiagram-v2
  state "No issue yet" as s0 {
    s1: Idea
    s2: Getting an opinion
    s3: Draft shown to you
    s4: Being interviewed
    s5: Reading a walkthrough
  }
  state "Todo" as s6 {
    s7: Waiting
  }
  state "In Progress" as s8 {
    s9: Building in steps
    s10: Rewriting the plan
    s11: Under review
    s12: Stopped, Claude asks you
  }
  state "In Review" as s13 {
    s14: At the merge gate
  }
  state "Done" as s15 {
    s16: Merged and closed
  }
  [*] --> s1
  s1 --> s2: you ask for an opinion (/advise)
  s1 --> s3: you run /define
  s1 --> s4: you ask for an interview (/interview)
  s1 --> s5: you ask for a walkthrough (/walkthrough)
  s2 --> s3: you run /define
  s2 --> s4: you ask for an interview (/interview)
  s2 --> s5: you ask for a walkthrough (/walkthrough)
  s3 --> s7: you give the go, Claude files the issue
  s4 --> s3: you run /define
  s5 --> s3: you run /define
  s5 --> s4: you ask for an interview (/interview)
  s7 --> s9: you run /implement
  s9 --> s10: a discovery changes the plan
  s9 --> s11: the steps are committed, a fresh agent reviews, else this session does
  s10 --> s9: the issue is rewritten (/final-state)
  s11 --> s9: findings come back in one area, Claude changes its method or a finding is worth another round
  s11 --> s14: no finding is worth another round
  s11 --> s12: 3 rounds pass, or the method needs you, Claude asks you
  s14 --> s16: you run /ship and give the go
  s12 --> s9: you answer, the work continues
  classDef purple fill:#f1e8ff,stroke:#7c4dcc,color:#3d2370
  classDef blue fill:#e6f0ff,stroke:#2f6fd6,color:#173a73
  classDef orange fill:#fff0e0,stroke:#e07a10,color:#7a3f05
  classDef yellow fill:#fff8d6,stroke:#c9a400,color:#5c4b00
  classDef teal fill:#def7f3,stroke:#1a9e8f,color:#0b4f47
  class s1 purple
  class s2 purple
  class s3 blue
  class s4 purple
  class s5 purple
  class s7 blue
  class s9 orange
  class s10 orange
  class s11 yellow
  class s12 orange
  class s14 yellow
  class s16 teal
```

### The full lifecycle

Everything else that can happen to an issue: `autopilot` runs the work without you, only for an issue you named or that has the `autopilot` label, and leaves it unmerged when it cannot confirm that again before the merge, `assess` and `sweep` check a waiting issue against the code, and `ship` warns you when the review is not clean.

```mermaid
---
title: "One piece of work, from idea to merge"
---
stateDiagram-v2
  state "No issue yet" as s0 {
    s1: Idea
    s2: Getting an opinion
    s3: Draft shown to you
    s4: Being interviewed
    s5: Reading a walkthrough
  }
  state "Todo" as s6 {
    s7: Waiting
    s8: Verdicts shown to you
    s9: Skipped, verdict in the loop report
  }
  state "In Progress" as s10 {
    s11: Building in steps
    s12: Rewriting the plan
    s13: Under review
    s14: Stopped, Claude asks you
    s15: Warned the review is not clean
    s16: Unmerged, authorization unconfirmed
  }
  state "Backlog" as s17 {
    s18: Judged not worth it
    s19: Verdicts shown to you
  }
  state "Canceled" as s20 {
    s21: Canceled
  }
  state "Done" as s22 {
    s23: Closed, the code already does it
    s24: Merged and closed
  }
  state "In Review" as s25 {
    s26: At the merge gate
    s27: Unmerged, authorization unconfirmed
  }
  [*] --> s1
  s1 --> s2: you ask for an opinion (/advise)
  s1 --> s3: you run /define
  s1 --> s4: you ask for an interview (/interview)
  s1 --> s5: you ask for a walkthrough (/walkthrough)
  s2 --> s3: you run /define
  s2 --> s4: you ask for an interview (/interview)
  s2 --> s5: you ask for a walkthrough (/walkthrough)
  s3 --> s7: you give the go, Claude files the issue
  s4 --> s3: you run /define
  s5 --> s3: you run /define
  s5 --> s4: you ask for an interview (/interview)
  s7 --> s11: you run /implement or /autopilot takes it (you named it or it has the autopilot label), /assess says current
  s7 --> s18: the subagent judges it not worth its cost
  s7 --> s8: you run /assess or /sweep
  s7 --> s9: /autopilot skips it (authorized), /assess says not current
  s11 --> s12: a discovery changes the plan
  s11 --> s13: the steps are committed, a fresh agent reviews, else this session does
  s18 --> s7: you move it back to Todo
  s18 --> s11: you run /implement
  s18 --> s19: you run /assess or /sweep
  s8 --> s7: you reject it or you approve current or drifted
  s8 --> s21: you approve superseded or obsolete
  s8 --> s23: you approve done
  s9 --> s11: /autopilot takes it (you named it or it has the autopilot label), /assess says current or you run /implement
  s9 --> s18: the subagent judges it not worth its cost
  s9 --> s8: you run /assess or /sweep
  s12 --> s11: the issue is rewritten (/final-state)
  s13 --> s11: findings come back in one area, Claude changes its method or a finding is worth another round
  s13 --> s26: no finding is worth another round
  s13 --> s14: 3 rounds pass, or the method needs you, Claude asks you
  s19 --> s18: you reject it or you approve current or drifted
  s19 --> s21: you approve superseded or obsolete
  s19 --> s23: you approve done
  s26 --> s24: you run /ship and give the go or the subagent confirms the project and label again, and ships it [in /autopilot]
  s14 --> s11: you answer, the work continues
  s14 --> s15: you run /ship
  s26 --> s27: the subagent cannot confirm the project and label, it does not merge
  s14 --> s24: the subagent confirms the project and label again, and ships it [in /autopilot]
  s14 --> s16: the subagent cannot confirm the project and label, it does not merge
  s15 --> s11: you answer, the work continues
  s15 --> s24: you give the go anyway
  s16 --> s14: you run /ship
  s27 --> s26: you run /ship
  classDef purple fill:#f1e8ff,stroke:#7c4dcc,color:#3d2370
  classDef blue fill:#e6f0ff,stroke:#2f6fd6,color:#173a73
  classDef tan fill:#f5ecdc,stroke:#a6793a,color:#5a3e14
  classDef orange fill:#fff0e0,stroke:#e07a10,color:#7a3f05
  classDef yellow fill:#fff8d6,stroke:#c9a400,color:#5c4b00
  classDef teal fill:#def7f3,stroke:#1a9e8f,color:#0b4f47
  class s1 purple
  class s2 purple
  class s3 blue
  class s4 purple
  class s5 purple
  class s7 blue
  class s8 tan
  class s9 blue
  class s11 orange
  class s12 orange
  class s13 yellow
  class s14 orange
  class s15 orange
  class s16 orange
  class s18 blue
  class s19 tan
  class s21 tan
  class s23 tan
  class s24 teal
  class s26 yellow
  class s27 orange
```

## Review bar

A reviewer can always find one more edge case, so the bar comes from the issue: its Business impact gives the weight of the work, and a small issue gets a small change and a short review. A fresh reviewer reads only the issue, the change, and the rules of the project, and raises only a finding the user would act on, never one that is unlikely or that fails safe. The loop ends when no blocker is left and no remaining finding is worth another round. When findings come back in one area, Claude questions its method instead of adding a guard, and after 3 rounds it stops and asks you. The reviewer classes each finding as a blocker, in scope (same root cause as the issue, or in the code it touches), or out of scope (a different root cause). Claude fixes the blockers and the in-scope findings worth their cost in the same branch, and keeps the out-of-scope findings for `ship`, which files a follow-up issue only for a reproduced bug or a feature of high value with a new root cause.

## Credits

- `interview` is the [interview prompt](https://x.com/trq212/status/2005315275026260309) by Thariq Shihipar.
- Many of the ideas behind this plugin are hevily inspired by [Matt Pocock](https://github.com/mattpocock/skills) and [Lauren Tan](https://github.com/cursor/plugins/tree/main/pstack).

To test a branch or a local clone, see [CONTRIBUTING.md](CONTRIBUTING.md). Changes and migration notes are in [CHANGELOG.md](CHANGELOG.md).

The plugin is under the MIT License, see `LICENSE`.
