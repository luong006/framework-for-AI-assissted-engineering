# Ship

A reusable skill kit that takes one owner and an AI agent from a raw idea to a product
running on the internet, one step at a time.

Every step ends with an artifact on disk. The agent does not move on because the chat
sounded convincing; it moves on when the file exists and its exit criteria are true.

## Why it exists

- **One step, one artifact, one decision.** Chat is for the next move; the file is the memory.
- **Hard gates where mistakes are expensive:** the data shape (step 3), the first deploy
  (step 6), spending money, and deleting data.
- **Evidence is a command and its real output.** A green tick without output is not evidence.
- **No invented facts.** Prices, limits and versions are looked up, dated and cited, or marked
  `TODO(verify: …)`.
- **Small on purpose.** One behavior per turn, one vertical slice per change.

## Requirements

- `bash` and `git`
- An agent host that discovers skills; the install path below targets OpenCode
- A deploy host account, chosen in step 6, only when the product needs one

## Quick start

```bash
git clone https://github.com/luong006/framework-for-AI-assissted-engineering.git
cd framework-for-AI-assissted-engineering

./scripts/install.sh                  # global: ~/.config/opencode/skills/ship
./scripts/install.sh .opencode        # project-local: ./.opencode/skills/ship

./scripts/new-project.sh ~/my-product "What it is, and for whom"
./scripts/new-project.sh ~/api --engineer   # technical owner line instead of the default
```

`install.sh` moves a previous install into `.backups/` and keeps the last three; it never
deletes the old one. `new-project.sh` creates the folder tree, `AGENTS.md`, `docs/`,
`db/`, `app/`, `skills/` and a `STATE.md` sitting at step 0, and never overwrites a file.

After installing, start a fresh session and say what you want to build. The agent reads
`docs/STATE.md`, the last ten entries of `docs/PROGRESS.md`, and the stage file for the
current step.

## Layout

```
ship/
  SKILL.md                     working style, routing, hard rules, lazy loading
  architecture/README.md       system map: layers, project structure, code boundaries
  stages/
    0-access.md                local or online intent, accounts, secrets
    1-idea.md                  brief, metric, non-goals, brand
    2-behavior.md              testable behaviors, 3–7 criteria, five-behavior cap
    3-erd.md                   crow's-foot ERD, one-line dictionary, six review questions
    4-database.md              engine, migrations, seed, reset, proof
    5-safety.md                secrets, private database, permission matrix, validation
    6-deploy.md                walking skeleton, /api/health, smoke test, rollback
    7-slice.md                 steps 7–8: vertical slice, preview, merge, regression
    9-ops.md                   runbook, rollback, backup and restore, alerts
    10-prelaunch.md            measurement, hardening, cost, legal when it applies
    11-launch.md               go/no-go, launch checklist, first two weeks, maintenance
  references/
    pipeline.md                11 steps: purpose, output, exit criteria
    rules.md                   numbered hard rules, quoted by id
    decisions.md               branches when the owner only has an idea
    craft.md                   API, screen states, money, concurrency, accessibility
    ontology.md                four layers, relationships, audit protocol
    memory.md                  STATE.md and PROGRESS.md formats
    quality.md                 evidence, test levels, three-attempt budget
    free-tier.md               dated platform and database limits
  templates/                   AGENTS.md, docs-README.md, skills-README.md
  scripts/check-erd.sh         lints the step-3 diagram; --require-approval closes the gate
  scripts/check-map.sh         lints the system-map shape (M0/M1/M2)

scripts/install.sh             installs the skill, with backups
scripts/new-project.sh         scaffolds a project at step 0
tests/run.sh                   regression tests for the checkers and the file set
```

## The pipeline

| Step | Artifact | Gate |
|---|---|---|
| 0 | `docs/0-intake/access.md` | local, browser-only or online, and who approves what |
| 1 | `docs/1-idea/brief.md` | one sentence, one metric with a number and a date |
| 2 | `docs/2-behavior/prd.md` | testable behaviors, no more than five |
| 3 | `docs/3-erd/erd.md` | **hard stop:** `ERD approved` line plus `erd_approved` in `STATE.md` |
| 4 | `db/README.md` | schema rebuilds from zero with one command |
| 5 | `docs/5-safety/architecture.md` | who sees which row, secrets stay server-side |
| 6 | `docs/6-deploy/plan.md` | real URL, `/api/health` 200/503, smoke test |
| 7–8 | `docs/7-slices/<slice>.md` | preview approved, then merged and regression-tested |
| 9 | `docs/9-ops/runbook.md` | a stranger can find rollback and restore |
| 10 | `docs/10-prelaunch/readiness.md` | measurement, hardening, cost, legal |
| 11 | `docs/11-launch/checklist.md` | go/no-go, first two weeks, monthly review |

Step 7–8 is one file and one loop: build one behavior end to end, prove it on a preview,
merge, keep the earlier slices green.

## Commands

```bash
./tests/run.sh                                 # checkers, stage set, reference set
./ship/scripts/check-erd.sh docs/3-erd/erd.md
./ship/scripts/check-erd.sh --require-approval docs/3-erd/erd.md   # step 4 gate
```

After `new-project.sh`, the two checkers are copied into the project's `scripts/`, so the
commands there are `./scripts/check-erd.sh` and `./scripts/check-map.sh`.

## What it is not

The kit is process, memory and evidence. It does not replace engineering judgment. A product
with payments, transactional email, background jobs, file upload, high traffic, a team, or
formal compliance needs more than this kit: CI templates, a real test strategy, security
review, observability, and a deployed pilot that reaches step 11.
