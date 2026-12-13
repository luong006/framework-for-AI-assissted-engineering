# {{PROJECT}}

{{ONE_SENTENCE}}

Owner: {{OWNER}}. {{OWNER_MODE}}

This project is built one step at a time. It is not an interview and not a code generator: the
agent drafts, the owner corrects, and every decision lands in a file.

## Read order

1. `docs/STATE.md` — the step, what is blocked, the next action.
2. The last ten entries of `docs/PROGRESS.md`.
3. The stage file for the current step in the `ship` skill.

Do not read the next step's file, do not read all of `stages/` or `references/`, and open
`docs/README.md` only when a task needs the folder map.

## Ask before you build

- Restate the request in one sentence. Cannot? Then you do not understand it yet.
- Idea-first is the default: draft the artifact from what the founder gave you, put guesses
  under `## Assumptions`, then ask at most two correction questions.
- Full interviews, up to five questions per batch, only when the founder asks or already brings
  the answers.
- Ask only the questions belonging to the current step.
- Answers go in the artifact. Never start coding on a plausible guess; a labelled draft the
  founder can correct is not a guess.

## Hard rules

- Never deploy to production, delete data, or spend money without approval.
- Never state a price, a limit or a credential from memory. Look it up and cite it, or mark it
  `TODO(verify: …)`.
- A step is done only when its artifact exists on disk and every exit criterion is true.
- One step per turn. One slice per change.
- Three attempts per claim, then root cause or stop and report. Never weaken a check to go green.
- Evidence means a command and its real output, not a summary.
- Reuse what the repo already has before adding a dependency.
- Never commit secrets; `.env.example` only.
- Talk plain: conclusion first, one decision per message, short, every term glossed in-line.

## Layout

| Path | Holds |
|---|---|
| `docs/` | decisions, plans, runbooks, per-step folders |
| `db/` | schema, migrations, seed |
| `app/` | the application |
| `skills/` | agent skills |
| `scripts/` | one-off and CI scripts |

Full contract: `docs/README.md`.

## Skills

Load the `ship` skill first: it holds the pipeline, the routing table, and the memory format.
Stage files are `stages/<n>-<name>.md` inside that skill; load only the current step's. Vendored
skills are recorded in `skills/lock.md`. Never paste a third-party ruleset into this file — it
would overwrite the map.

## Sub-agents

They inherit nothing. Give: project path, files to read first, one slice, files it may change,
files it must not touch, acceptance criteria, where to write, and "do not deploy".

## Commands

- build: `<command>`
- test: `<command>`
- run locally: `<command>`
- deploy: `<how, and to which environment>`
