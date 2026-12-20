# Ship

**A skill kit that takes an idea from one paragraph to a real URL — one step, one artifact, one decision at a time.**

[![Shell](https://img.shields.io/badge/shell-bash-1f425f.svg)](#requirements)
[![Platform](https://img.shields.io/badge/platform-linux%20%7C%20macOS-lightgrey.svg)](#requirements)
[![Pipeline](https://img.shields.io/badge/pipeline-11%20steps-blue.svg)](#the-11-steps)
[![Hosts](https://img.shields.io/badge/hosts-OpenCode%20%7C%20Codex%20%7C%20Claude%20Code-8a2be2.svg)](#requirements)

Ship is a reusable skill for AI coding agents. It drives a product from a raw idea to a
deployed, operated application in 11 numbered steps — idea, behavior, data model, database,
safety, first deploy, vertical slices, operations, pre-launch and launch — and every step ends
with a file on disk whose exit criteria can be checked.

```bash
./scripts/install.sh
./scripts/new-project.sh ~/my-product "What it is, and for whom"
```

Then open a fresh session and say what you want to build. Nothing important lives only in the
chat.

> **Status:** early and honest. The pipeline is specified end to end; the next milestone is a
> full step 0–11 pilot on a real project. See [What it is not](#what-it-is-not).

## Why Ship

AI agents jump to code, lose context between sessions, invent prices and quotas, and skip the
boring edges — migrations, secrets, error states, rollback. Ship counters each failure with a
written contract instead of a prompt:

- **One step, one artifact, one decision.** The chat is for the next move; the file is the memory.
- **Hard gates where mistakes are expensive:** the data shape (step 3), the first deploy
  (step 6), spending money, and deleting data. The agent stops and waits for a human.
- **Evidence is a command and its real output.** A green tick without output is not evidence.
- **No invented facts.** Prices, limits and versions are looked up, dated and cited, or marked
  `TODO(verify: …)`.
- **Small on purpose.** One behavior per turn, one vertical slice per change, at most five
  behaviors in v1.
- **Built for a non-technical owner.** Plain language in chat, precise artifacts on disk, and
  the option to switch to a technical-owner voice with `--engineer`.

## How it works

At session start the agent reads exactly three things: `docs/STATE.md`, the last ten entries of
`docs/PROGRESS.md`, and the stage file for the current step. Nothing else — no whole-pipeline
re-read, no token waste.

When the owner only has an idea, the agent drafts the step's artifact from their paragraph,
marks every guess under `Assumptions`, and asks at most two correction questions. The owner
edits a draft instead of answering a quiz.

## The 11 steps

| Step | Artifact | Gate |
|---|---|---|
| 0 | `docs/0-intake/access.md` | local, browser-only or online — and who approves what |
| 1 | `docs/1-idea/brief.md` | one sentence, one metric with a number and a date |
| 2 | `docs/2-behavior/prd.md` | testable behaviors, no more than five |
| 3 | `docs/3-erd/erd.md` | **hard stop:** `ERD approved` line plus `erd_approved` in `STATE.md` |
| 4 | `db/README.md` | schema rebuilds from zero with one command |
| 5 | `docs/5-safety/architecture.md` | who sees which row; secrets stay server-side |
| 6 | `docs/6-deploy/plan.md` | real URL, `/api/health` 200/503, smoke test |
| 7–8 | `docs/7-slices/<slice>.md` | preview approved, then merged and regression-tested |
| 9 | `docs/9-ops/runbook.md` | a stranger can find rollback and restore |
| 10 | `docs/10-prelaunch/readiness.md` | measurement, hardening, cost, legal when it applies |
| 11 | `docs/11-launch/checklist.md` | go/no-go, first two weeks, monthly review |

Steps 0–6 happen once; steps 7–8 repeat for every vertical slice — build one behavior end to
end, prove it on a preview, merge, keep earlier slices green. The full stage contracts are in
[`ship/references/pipeline.md`](ship/references/pipeline.md).

## Quick start

```bash
git clone https://github.com/luong006/framework-for-AI-assissted-engineering.git
cd framework-for-AI-assissted-engineering

# 1. Install the skill
./scripts/install.sh                  # global:   ~/.config/opencode/skills/ship
./scripts/install.sh .opencode        # project:  ./.opencode/skills/ship

# 2. Scaffold a new project at step 0
./scripts/new-project.sh ~/my-product "What it is, and for whom"
./scripts/new-project.sh ~/api --engineer   # technical-owner line instead of the default
```

`install.sh` moves a previous install into `.backups/` and keeps the last three; it never
deletes the old one. `new-project.sh` creates the folder tree, `AGENTS.md`, `docs/`, `db/`,
`app/`, `skills/`, `.gitignore`, `.env.example`, `.gitattributes`, `opencode.json` and a
`STATE.md` sitting at step 0 — and never overwrites an existing file.

## What's in the box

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
    pipeline.md                the 11 steps: purpose, output, exit criteria
    rules.md                   36 numbered hard rules, quoted by id
    decisions.md               branches for when the owner only has an idea
    craft.md                   API, screen states, money, concurrency, accessibility
    ontology.md                actor/action/record/service, relationships, audit protocol
    memory.md                  STATE.md and PROGRESS.md formats
    quality.md                 evidence, test levels, three-attempt budget
    free-tier.md               dated platform and database limits
  templates/                   AGENTS.md, docs/README.md, skills/README.md
  scripts/check-erd.sh         lints the step-3 diagram; --require-approval closes the gate
  scripts/check-map.sh         lints the system-map shape (M0/M1/M2)

scripts/install.sh             installs the skill, with backups
scripts/new-project.sh         scaffolds a project at step 0
tests/run.sh                   regression tests for the checkers, scaffold and installer
```

Start with [`ship/SKILL.md`](ship/SKILL.md) if you want to read the method itself.

## The hard rules, in short

All 36 rules live in [`ship/references/rules.md`](ship/references/rules.md) and are quoted by
id. The ones that shape every session:

- **Files, not chat (R5).** A step is done only when its artifact exists on disk and every exit
  criterion is met.
- **Real output (R6).** After changing code, run the real build and test command and quote it.
- **No invented numbers (R2, R19).** A price, quota, version or credential is looked up and
  dated, or marked `TODO(verify: …)`.
- **Hard stops (R1, R36).** No deploy to production or destructive migration before approval;
  after the first production deploy, no destructive command on production or real data.
- **Small diffs (R11).** One slice per change, not one sprint.
- **Three attempts (R29–R30).** Fix the root cause or stop; never weaken a test to get green.

## Checkers and tests

```bash
./tests/run.sh                                                      # checkers, stage set, reference set
./ship/scripts/check-map.sh docs/1-idea/system-map.md               # step-1 system map
./ship/scripts/check-erd.sh docs/3-erd/erd.md                       # step-3 ERD shape
./ship/scripts/check-erd.sh --require-approval docs/3-erd/erd.md    # step-4 gate
```

After `new-project.sh`, both checkers are copied into the project's `scripts/`, so the commands
there are `./scripts/check-erd.sh` and `./scripts/check-map.sh`. They check shape and
cross-references, not meaning: a person still answers the review questions.

## Requirements

- `bash` and `git`
- `check-map.sh` needs bash 4 or newer (macOS ships 3.2; the script re-execs a newer bash when
  one is installed, e.g. `brew install bash`)
- An agent host that discovers skills. `install.sh` targets OpenCode's `skills/` folders; for
  Codex, Claude Code, Antigravity or any other host, the project's `AGENTS.md` is the
  authoritative entry point (`ship/architecture/README.md` has the adapter table)
- A deploy host account, chosen in step 6, only when the product needs one

No runtime, package manager or Python is required.

## FAQ

**Do I need to know how to code?**
No. The default voice explains every term in plain language and makes technical choices with a
reason. If you do code, `--engineer` switches to a shorter, straight-to-the-decision voice while
keeping every approval gate.

**Does it work with Claude Code or Codex, not just OpenCode?**
The kit is plain Markdown plus two shell checkers, and every project ships an `AGENTS.md`. Only
`install.sh` is OpenCode-specific today.

**What if the project already exists?**
The agent adopts an existing repository instead of scaffolding over it: it writes `STATE.md`
from what is there and audits it against the quality rules.

**Can I stop in the middle?**
Yes. `STATE.md` holds the current step, what is blocked on a human, assumptions and the next
action, so a new session continues where the last one stopped.

**Why 11 steps instead of a single prompt?**
Because the failure modes of AI-built products are spread across time: skipped thinking,
invented facts, missing safety, nothing tested. Each step is a cheap checkpoint.

## What it is not

The kit is process, memory and evidence. It does not replace engineering judgment. A product
with payments, transactional email, background jobs, file upload, high traffic, a team, or
formal compliance needs more than this kit: CI templates, a real test strategy, security
review, observability, and a deployed pilot that reaches step 11.

It is also not a code generator: there is no app scaffold, only the project skeleton, the
rules, and the checkpoints.
