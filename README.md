# pipe-skills

**You decide what’s worth building and how you’ll know it worked. The agent builds, checks and reviews the change. You decide when to merge.**

pipe-skills brings this workflow to Claude Code, Codex and Cursor. Linear or GitHub Issues holds the outcome, decisions and evidence so you can switch projects and pick up where you left off.

## Start with one habit

Before delegating a task, decide what evidence would let you step away.

Suppose you spend an hour checking by hand, every time, that a nightly export holds every order of the day. You already have something valuable for the agent to work with — the orders table, which you trust. Try this request.

> Fix the daily order export so that it holds every order of the day. For each of the last 30 days, compare the row count of the export with the row count of the orders table. If any day differs, find the cause, fix the code and rerun the comparison across all 30 days. Bring me the change for review only when every day matches exactly.

A deterministic check gives the agent a way to correct its own mistakes. You set the acceptance criterion once. The agent can then test each fix against the same table without waiting for you.

## From a manual check to a verified result

After [installation](#install) and [setup](#setup), three skills take this example through Linear or GitHub Issues. We use short names like `/define` here. In Claude Code, type `/pipe-skills:define`, in Codex `$define` and in Cursor `/define`.

1. **Define the outcome with `/define`.** Give it the request above. Check that the draft captures the hour of manual work per check and the requirement that every day matches. Approve filing the issue.
2. **Delegate with `/implement ACM-42`.** Substitute your issue ID. The agent fixes the export and compares its output with the orders table. Here’s what the agent might see on one day as it works.

   | Orders | In the table | First run | After the fix |
   |---|---:|---:|---:|
   | Between 00:00:01 and 23:59:59 | 1,204 | 1,204 | 1,204 |
   | At exactly 00:00:00 | 3 | **0** | 3 |

   The count check fails. The agent traces the gap to orders exactly at the start of the day. The query uses `created_at > start`, which excludes them, and the table counts them. The agent changes the condition to `>=` and reruns the checks on every day.

3. **Review the verified change.** Only after every day matches exactly does the agent hand you the change and the passing comparison. You can now judge whether the fix meets your needs.
4. **Run `/ship ACM-42` when satisfied.** The agent merges the change and closes the issue.

## Learn the next skill when you need it

| When you want to… | Discover |
|---|---|
| Think before acting | `/advise`, `/interview` |
| Deliver your first outcome | `/define`, `/implement`, `/ship` |
| Understand a change or review someone else’s work | `/walkthrough`, `/review` |
| Keep several projects moving | `/assess`, `/sweep` |
| Delegate low-risk work unattended | `/autopilot` |
| Refine how your agents work | `/away`, `/final-state`, `/promote-rule` |

### Who decides to merge?

- **You decide.** Use `/implement` for customer-facing or hard-to-reverse changes. Review the evidence before you run `/ship`. If you’re stepping away, `/away` checks access and gathers questions up front. It grants no extra permissions.
- **The agent decides.** Use `/autopilot` for low-risk work you trust the agent to merge unattended, even if review still has findings after three rounds.

To preview the default queue, filter the project to `Todo` with the `autopilot` label and exclude parents with children. For an initiative, name one project. An empty queue does nothing. To delegate just two issues, run `/pipe-skills:autopilot ACM-42 ACM-43`. Those IDs alone are authorized, even without labels.

The queue freezes at launch. Blocked or stale issues can be skipped. Removing the label before the final merge check stops a label-authorized merge. The report groups shipped, skipped and unresolved issues.

[Install](#install) · [Set up the tracker](#setup) · [All skills](#skills) · [Workflow diagrams](#how-the-skills-fit-together)

## Install

### Claude Code

```text
/plugin marketplace add felipeam86/pipe-skills
/plugin install pipe-skills@pipe-skills
```

### Codex

```sh
codex plugin marketplace add felipeam86/pipe-skills
codex plugin add pipe-skills@pipe-skills
```

Start a new chat. Type `$` and select the skill from `pipe-skills`.

### Cursor

```sh
cursor-agent plugin marketplace add https://github.com/felipeam86/pipe-skills
```

Install `pipe-skills` from the marketplace in **Customize**.

## Setup

Authenticate `gh` for GitHub repositories, and connect Linear when you track work there. Run `/setup` in the project to check access and record the tracker, Linear or GitHub Issues, with its team and project or initiative, or its GitHub project.

| Agent | Set up the project | Implement an issue |
|---|---|---|
| Claude Code | `/pipe-skills:setup` | `/pipe-skills:implement ACM-42` |
| Codex | `$setup` | `$implement ACM-42` |
| Cursor | `/setup` | `/implement ACM-42` |

The skill table uses Claude Code commands. The charts use short skill names. In Cursor, `/review` collides with Cursor’s built-in review command; choose `/review` from `pipe-skills`.

## Skills

The pipeline:

| Skill | What it does | Example |
|---|---|---|
| `/setup` | Checks access to the tracker, Linear or GitHub Issues, and its team, project or initiative. Records the tracker in `AGENTS.md` or `CLAUDE.md`. | `/pipe-skills:setup` |
| `/define` | Files an issue that is the specification of its own implementation in the outcome it serves, or a new outcome, or updates one after the plan changes. | `/pipe-skills:define file an issue for the CSV export we just discussed` |
| `/assess` | Judges whether one `Backlog` or `Todo` issue still matches the code and its goal, and gives a verdict with the evidence. It changes nothing: after your go, the session applies the verdict and posts the review comment. | `/pipe-skills:assess ACM-42` |
| `/implement` | Implements one issue in the selected checkout, commits validated steps and stops at the merge gate after review. | `/pipe-skills:implement ACM-42` |
| `/review` | Reviews a pull request or a branch, and gives a merge verdict first. | `/pipe-skills:review 118` |
| `/ship` | Squash-merges, after it merges the target into the branch only when GitHub refuses the merge, closes the issue, files only the follow-ups that earn an issue, and cleans up the branch and the worktree. | `/pipe-skills:ship ACM-42` |
| `/sweep` | Runs `/assess` on every `Backlog` and `Todo` issue, or on the issues you name, reports the verdicts, and applies only the ones you approve: a review comment, a rewrite, a close, or a cancel. | `/pipe-skills:sweep` or `/pipe-skills:sweep ACM-42` |
| `/autopilot` | Implements and merges only named IDs or, with no IDs, labeled `Todo` issues in one project. | `/pipe-skills:autopilot` |

Working style:

| Skill | What it does | Example |
|---|---|---|
| `/advise` | Gives an opinion or a plan, and changes no file. | `/pipe-skills:advise is this cache layer worth it?` |
| `/walkthrough` | Builds one interactive HTML report that explains a subject or prepares a decision, with hovers, progressive disclosure, and a reply that you paste back into the session. | `/pipe-skills:walkthrough the options for the cache layer` |
| `/interview` | Interviews you in depth to write a specification. | `/pipe-skills:interview the onboarding redesign` |
| `/final-state` | Edits a document, an issue, or a comment so that it states only the settled decision, removes traces of previous ones, and keeps the rationale. | `/pipe-skills:final-state docs/design.md` |
| `/promote-rule` | Turns a correction you just made into a durable rule, at the level it governs. | `/pipe-skills:promote-rule` |
| `/away` | Before you leave the agent to work alone for hours, proves each access the work needs, asks all its questions at once, and tells you when you can go. | `/pipe-skills:away migrate the app tonight; I can't answer questions` |

## How the skills fit together

Each arrow shows who acts and which skill runs. The [model and TLC checks](docs/statecharts/README.md) follow one issue through Linear or GitHub Issues. You run `/setup` before the first issue. You can run `/promote-rule` and `/away` at any time.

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
    s12: Review paused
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
  s3 --> s7: you give the go, the agent files the issue
  s4 --> s3: you run /define
  s5 --> s3: you run /define
  s5 --> s4: you ask for an interview (/interview)
  s7 --> s9: you run /implement
  s9 --> s10: a discovery changes the plan
  s9 --> s11: a fresh agent reviews the commit [when available] or the same session reviews it [otherwise]
  s10 --> s9: the issue is rewritten (/final-state)
  s11 --> s9: findings come back in one area, the agent changes its method or a finding is worth another round
  s11 --> s14: no finding is worth another round
  s11 --> s12: three review rounds pass or the method needs your input
  s14 --> s16: you run /ship and give the go
  s12 --> s9: the agent asks you and continues after your answer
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

Everything else that can happen to an issue: `/autopilot` runs the work without you, `/assess` and `/sweep` check a waiting issue against the code, and `/ship` warns you when the review is not clean.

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
    s8: Skipped, verdict in autopilot report
    s9: Verdicts shown to you
  }
  state "In Progress" as s10 {
    s11: Building in steps
    s12: Rewriting the plan
    s13: Under review
    s14: Review paused
    s15: Warned the review is not clean
  }
  state "Backlog" as s16 {
    s17: Judged not worth it
    s18: Verdicts shown to you
  }
  state "Canceled" as s19 {
    s20: Canceled
  }
  state "Done" as s21 {
    s22: Closed, the code already does it
    s23: Merged and closed
  }
  state "In Review" as s24 {
    s25: At the merge gate
    s26: Unmerged, authorization unconfirmed
  }
  [*] --> s1
  s1 --> s2: you ask for an opinion (/advise)
  s1 --> s3: you run /define
  s1 --> s4: you ask for an interview (/interview)
  s1 --> s5: you ask for a walkthrough (/walkthrough)
  s2 --> s3: you run /define
  s2 --> s4: you ask for an interview (/interview)
  s2 --> s5: you ask for a walkthrough (/walkthrough)
  s3 --> s7: you give the go, the agent files the issue
  s4 --> s3: you run /define
  s5 --> s3: you run /define
  s5 --> s4: you ask for an interview (/interview)
  s7 --> s11: /autopilot takes a named ID or labeled Todo, /assess says current or you run /implement
  s7 --> s17: autopilot judges it not worth its cost
  s7 --> s8: /autopilot skips it, /assess says not current
  s7 --> s9: you run /assess or /sweep
  s11 --> s12: a discovery changes the plan
  s11 --> s13: a fresh agent reviews the commit [when available] or the same session reviews it [otherwise]
  s17 --> s7: you move it back to Todo
  s17 --> s11: you run /implement
  s17 --> s18: you run /assess or /sweep
  s8 --> s11: /autopilot takes a named ID or labeled Todo, /assess says current or you run /implement
  s8 --> s17: autopilot judges it not worth its cost
  s8 --> s9: you run /assess or /sweep
  s9 --> s7: you reject it or you approve current or drifted
  s9 --> s20: you approve superseded or obsolete
  s9 --> s22: you approve done
  s12 --> s11: the issue is rewritten (/final-state)
  s13 --> s11: findings come back in one area, the agent changes its method or a finding is worth another round
  s13 --> s25: no finding is worth another round
  s13 --> s14: three review rounds pass or the method needs your input
  s18 --> s17: you reject it or you approve current or drifted
  s18 --> s20: you approve superseded or obsolete
  s18 --> s22: you approve done
  s25 --> s23: /autopilot confirms authorization and ships it or you run /ship and give the go
  s25 --> s26: /autopilot cannot confirm project and label
  s14 --> s23: /autopilot confirms authorization and ships it
  s14 --> s26: /autopilot cannot confirm project and label
  s14 --> s11: the agent asks you and continues after your answer
  s14 --> s15: you run /ship
  s15 --> s11: the agent asks you and continues after your answer
  s15 --> s23: you give the go anyway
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
  class s8 blue
  class s9 tan
  class s11 orange
  class s12 orange
  class s13 yellow
  class s14 orange
  class s15 orange
  class s17 blue
  class s18 tan
  class s20 tan
  class s22 tan
  class s23 teal
  class s25 yellow
  class s26 yellow
```

## Review bar

A fresh reviewer reads the issue, the diff for the requested commit and the project rules. When the host cannot delegate, the implementing session reviews the same evidence. The issue’s business impact sets the depth of review. The agent fixes blockers and in-scope findings worth another round, then records the reviewed commit and remaining findings at the merge gate. After three unresolved rounds it asks for your input. In `/autopilot` it proceeds to `/ship`.

## Session names

When you type `implement`, `assess`, `review`, `ship`, or `define` with an issue, a hook of the plugin names the session `/<skill> <ISSUE-N> - <Issue title>`, for example `/assess GH-12 - Add the away skill to prepare work that Claude does alone while the user is away`. The hook needs `python3`. For a Linear issue, it reads the title with the key in the `LINEAR_API_KEY` environment variable, and without a key the name is `/<skill> <ISSUE-N>`. A skill that Claude starts by itself, such as each issue of `autopilot`, does not rename the session, because Claude Code fires the hook only on a prompt that you type.

## Credits

- `/interview` is the [interview prompt](https://x.com/trq212/status/2005315275026260309) by Thariq Shihipar.
- Many of the ideas behind this plugin are heavily inspired by [Matt Pocock](https://github.com/mattpocock/skills) and [Lauren Tan](https://github.com/cursor/plugins/tree/main/pstack).

The plugin is under the MIT License, see `LICENSE`.
