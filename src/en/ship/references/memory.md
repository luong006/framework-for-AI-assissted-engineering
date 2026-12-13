# Memory

Two files, two jobs. `STATE.md` is the snapshot, `PROGRESS.md` is the log. Mixing them is why
agents drift: a snapshot that also keeps history becomes too long to read carefully.

| File | Shape | Read | Write |
|---|---|---|---|
| `docs/STATE.md` | snapshot, under 20 lines | every session, first | end of every turn |
| `docs/PROGRESS.md` | append-only log, newest last | last 10 entries at session start | one entry per turn |

`docs/adr/` and `docs/research/` are long-term memory. Read only when a decision or a fact is
questioned.

## STATE.md

```markdown
# State

step: 4
step_status: in_progress
artifacts:
  - docs/1-idea/brief.md
  - docs/3-erd/erd.md
open_questions:
  - Will two guests ever share one table? (blocks the bookings schema)
blocked_on_human:
  - Approve the monthly cost ceiling of $20
assumptions:
  - Email is the only notification channel in v1
skills_used:
  - ship
next_action: Write the first migration and db/seed/seed.sql
last_updated: 2026-12-11
```

## Field rules

| Field | Values | Rule |
|---|---|---|
| `step` | `0`–`11`, or `done` | The step currently open. Only one. |
| `step_status` | `in_progress`, `awaiting_human`, `passed` | `passed` only when every exit criterion is true. |
| `artifacts` | relative paths | Files that actually exist. Never a planned file. |
| `open_questions` | one line each | Each line says what it blocks. |
| `blocked_on_human` | one line each | Only the founder can: approve, pay, decide, give access. |
| `assumptions` | one line each | Defaults taken without asking. |
| `skills_used` | skill IDs | Third-party skills loaded, and why (R22). |
| `next_action` | one imperative sentence | Concrete enough to start cold. |
| `last_updated` | `YYYY-MM-DD` | Date of this edit. |

## Where an unknown goes

| Kind of unknown | Goes to | Why |
|---|---|---|
| A product choice the agent can propose | `assumptions` + `## Assumptions` in the artifact | the founder corrects one line |
| A fact that may change: price, limit, version, regulation | `TODO(verify: ...)` in the artifact; `open_questions` if it blocks the step | it must be checked, never guessed |
| An irreversible decision only the founder can make: money, account, deploy, deletion, legal | `blocked_on_human` | the agent must not act |
| A skill that is missing | `TODO(skill: ...)` | do the work by hand and record the gap |

One unknown goes to exactly one place. Putting a price under `assumptions` is a guess; putting
a product choice under `blocked_on_human` stalls the project.

## PROGRESS.md

One entry per turn, six fields in this order.

```markdown
## 2026-12-11 · step 3 · erd v2
did: added bookings.hold_expires_at; split tables into tables + time_slots
decided: a slot is per table, not per seat
changed: docs/3-erd/erd.md, docs/STATE.md
verified: Mermaid renders, 6 tables, no orphan relation
next: owner confirms the slot rule, then step 4
blocked: none
```

Newest last, append only. `did` states an outcome, not an activity. Any `decided` that a later
step depends on also gets an ADR. Never delete an entry to hide a mistake; add one that says
what was wrong and what fixed it.

## Update discipline

- Update both at the end of every turn, even when nothing advanced.
- Move a step to `passed` in the same edit that writes its final artifact.
- Clear the `open_questions` a step answered; set `next_action` to the next step's first task.
- `blocked_on_human` must be empty before any production deploy (R1).
- Steps 7–8 repeat: `step` is `7` while a slice is built and `8` while it merges; both load
  `stages/7-slice.md`.
- `STATE.md` missing but artifacts present? Rebuild it from them, then say you did.

## Reading at session start

1. `docs/STATE.md`
2. Last ten entries of `docs/PROGRESS.md`, read from the end
3. `blocked_on_human` — if not empty, say it before anything else
4. The artifact for the current step

Then answer three questions before touching anything: what was the last thing actually
verified, is there a decision I am about to reverse, is there a `blocked` line still true.
