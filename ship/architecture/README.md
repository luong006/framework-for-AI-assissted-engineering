# Architecture

**This folder is the map of the kit, not of a product.** It holds one file on purpose: no
empty subfolders, no project data. A generated project keeps its architecture where the work
happens — decisions in `docs/adr/`, boundaries in `docs/5-safety/architecture.md`, runtime in
`docs/6-deploy/plan.md`, storage in `db/README.md`. Empty folders here would imply they are
read or filled; they are not.

The system map. When the map and the files disagree, the map is wrong — fix it here first.

## Layers

| Layer | Lives in | Owns | Loaded |
|---|---|---|---|
| Shared skill | this pack | pipeline, memory, rules, routing | once, kept in context |
| Stage files | `stages/<n>-<topic>.md` | one step's craft: questions, procedure, checklist | only when that step runs |
| Vendored skills | the project's `skills/` | craft we will not rewrite: diagrams, styling, a platform's deploy steps | only when relevant |
| Project files | the project | facts: brief, ERD, schema, code, runbook | on demand |

The shared skill never contains step-specific procedure. A stage file never contains the
safety rules. Vendored skills never override either (R21).

**Why stage files, not 11 skills.** Every installed skill adds a description to every session
and is paid for in tokens. Eleven skills to save one read is a bad trade. Stage files are read
only when their step runs, which is exactly when the craft is needed. If a stage later needs to
be a standalone skill (a host cannot read files, a team wants to install only that step), the
file moves without rewriting its content.

## Project structure

```
<project>/
  AGENTS.md              the map every session reads
  opencode.json          skills and plugin config
  skills/                vendored skills; lock.md records provenance
  docs/
    README.md            the project's copy of the folder contract
    STATE.md             snapshot       PROGRESS.md  log
    backlog.md           ideas parked on purpose
    adr/  research/      decisions and dated facts
    0-intake/ 1-idea/ 2-behavior/ 3-erd/ 5-safety/
    6-deploy/ 7-slices/ 9-ops/ 10-prelaunch/ 11-launch/
  db/                    step 4: migrations/, seed/, reset.sh, generated schema.sql
  app/                   steps 6–8: the application
  scripts/               check-map.sh, check-erd.sh, one-off and CI scripts
```

The folder number is the step number. Steps that produce code own a code folder (4 → `db/`,
7-8 → `app/`); step 6 writes the first `app/` and owns `docs/6-deploy/`. Every step that writes a
decision also writes a folder under `docs/`.

## Code layout

One deployable application by default (R33). A separate API, a second service or a monorepo is
a decision with a cost, and it needs an ADR. The boundary is named even when the code lives in
one app:

```
app/
  src/
    web/        pages, components, styles          front end
    api/        routes, handlers, server actions   back end
    shared/     types, validation, constants       both
  tests/
    unit/  e2e/
  .env.example
```

- A framework with its own convention wins over the names above (for example Next.js
  `app/` routes). What matters is that **the boundary exists and is written down**, not the
  folder name.
- Nothing in `web/` imports from `api/` directly; it calls the endpoint. Nothing in `api/`
  formats HTML.
- `shared/` holds no secrets and no database access.
- If the app must split: `apps/web/`, `apps/api/`, `packages/shared/`, plus an ADR explaining
  which measured reason forced it (cold start, runtime, team, a paid-tier limit).
- Rules and validation live on the server. The client repeats them for speed, never as the
  only check.

`docs/5-safety/architecture.md` records the boundary and who may read which data;
`docs/6-deploy/plan.md` records what deploys where.

## Traceability

One chain ties every artifact to the metric the founder chose. No step may invent a link the
previous step did not make:

```
brief metric → behavior B# → table (Serves) → slice → test/check → runbook/alert
```

- Step 1 names the metric and its target. Step 2 gives it a `B#`. Step 3 writes `Serves` on
  every table. Step 7 opens one slice per behavior. Step 8 attaches a test to the behavior's
  main path. Step 9 writes the alert and runbook line for that same behavior.
- Every artifact names the ids it came from at the top, e.g. `Covers: B1, B4`.
- These are errors, not style: a table that serves no behavior, a slice with no `B#`, a test
  that proves no behavior, an alert nobody can act on.

Before a step closes, read back the ids it produced and search for them in the next step's
input. A missing id stops the step; it is never filled in from imagination.

| Handoff | Must carry | Check |
|---|---|---|
| 1 → 2 | metric, target | the metric is quoted in each behavior's `Why` |
| 2 → 3 | each `B#` and its data | every table names a `B#`; every `B#` has a home |
| 3 → 4 | tables, key fields, delete rules | the schema has every table and column |
| 4 → 5 | owner column and delete rule per table | every table has a matrix row |
| 5 → 6 | environment variables, connection rule, public paths | the deploy plan uses them unchanged |
| 6 → 7 | live URL, preview, hosted schema | the first slice has somewhere to run |
| 7 → 8 | behavior and acceptance | the test names the `B#` it proves |
| 8 → 9 | deploy commands, checks | the runbook names the check and who acts on it |
| 9 → 10 | alerts, runbook | the pre-launch review reads the real log, not a promise |
| 10 → 11 | metric, alerts, cost, legal decision | the go/no-go reads them |

## Testing and CI

| File | Holds |
|---|---|
| `app/tests/unit/` | rule tests: one per branch of a business rule |
| `app/tests/e2e/` | the golden path, run against a real build |
| `.github/workflows/ci.yml` or the host's CI config | install, build, test on every push (step 6) |

A local run must be possible with two commands, which `AGENTS.md` names. CI that exists only
in the cloud is CI nobody can run on a laptop, and the founder will be told to "wait for the
pipeline".

## Stage file contract

Every stage file has these sections in this order, so the router can trust it.

```markdown
---
name: Ship <step>
description: <one sentence: what this step produces, when to load it>
---

## Load when
## Inputs
## Ask before you build    2 questions idea-first, max 5 answers-first
## Procedure
## Output shape
## Exit criteria
## Hand off
## Common failures
```

`Ask before you build` is what makes the agent useful instead of merely fast. A stage file
without it is rejected.

Before the procedure, the agent writes the three-line frame from `SKILL.md`: step and artifact,
boundary, one move. A stage file that cannot say what it will not do is rejected too.
`tests/run.sh` fails when a required section is missing or out of order.

## Orchestration

**Use a sub-agent** when two or more slices are independent, or a review and an audit can run
on different parts of the tree, or research separates cleanly from implementation.

**Never** when the work changes the schema, when decisions depend on each other, or when the
answer needs this conversation.

**Brief.** A sub-agent inherits nothing, so the brief must be self-contained:

```
Project: <path>
Read first: docs/STATE.md, docs/PROGRESS.md (last 10), the current step's artifact
Step: 7-8, slice 3
Goal: <the one behavior>
May change: app/booking/**, db/migrations/**
Must not touch: everything else
Acceptance: <the Given/When/Then lines>
Write: docs/7-slices/slice-03-<slug>.md, and append to docs/PROGRESS.md
Do not deploy. Report: files changed, tests run, real output, open questions.
```

**Merge.** Read the report before the code. A report with no test output or no file list is
rejected and the work is redone.

## Hosts

Everything must work from files alone: not every host passes context to sub-agents, and some
read only `AGENTS.md`.

| Host | Discovery | Adapter |
|---|---|---|
| OpenCode | `.opencode/skills/` or a `skills` array | native |
| Codex / Claude Code | `AGENTS.md`, `CLAUDE.md`, `.claude/skills/` | `AGENTS.md` stays authoritative |
| Antigravity / Kilo / others | `AGENTS.md` plus their rules folder | copy or symlink `AGENTS.md` |
| Any sub-agent | nothing inherited | the brief above is mandatory |

Never "as we discussed earlier": if a sub-agent needs it, it must be in its brief or in a file
it is told to read.
