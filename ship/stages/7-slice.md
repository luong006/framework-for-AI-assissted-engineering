---
name: Ship 7–8 — Vertical slice
description: Steps 7–8 of the pipeline, repeated for every behavior. Build one behavior end to end from database to screen, prove it on a preview URL, merge, and keep the previous slices green. Load when STATE.md is at step 7 or 8, or when a shipped slice needs a fix.
---

# Steps 7–8 — Vertical slice

This is where the product is actually built. One turn finishes **one behavior**, not one layer.
A slice starts at the database and ends at a screen a person can use, with a test and a preview
URL. Then the next slice starts.

**Step 7 ends at an approved preview. Step 8 is the merge to production, the regression run and
the health check.** In one turn, do 7 then 8; `STATE.md` says `step: 7` while building and
`step: 8` while merging. Production merge needs the standing approval written in
`docs/6-deploy/plan.md`; without that line, stop at the preview and ask.

The loop is deliberately small: a slice that cannot be demonstrated alone is too big.

## Load when

- `docs/STATE.md` has `step: 7` or `step: 8`.
- `docs/6-deploy/plan.md` has an open slice.
- A shipped slice breaks, or a criterion was not really met.

## Inputs

- `docs/6-deploy/plan.md` — the ordered slice list; take the top open one unless the founder
  names another reason.
- `docs/2-behavior/prd.md` — the `B#`, its criteria and its refusal path.
- `docs/3-erd/erd.md` and `db/README.md` — the tables and columns that already exist.
- `docs/5-safety/architecture.md` — the row for this table: who may read and write.
- `references/craft.md` — the API, UI, concurrency and money contract. Read it before the first
  route of the slice, not after the code is written.
- `AGENTS.md` — the real build, test and run commands.
- `docs/7-slices/` — the previous slice notes, so the regression list is real.
- `design/` — UI code from Stitch/Figma, or a mockup image plus `design/tokens.md`, when the
  founder brings existing UI. If not, skip the "Existing UI" section below.

## One slice, one behavior

| A slice is | A slice is not |
|---|---|
| One `B#`, demonstrable on a preview | "Finish the API" |
| Database → API → UI for that behavior | "Finish the front end" |
| Its acceptance lines and refusal path | A list of screens |
| A test or a manual check with real output | "It works on my machine" |
| Small enough to review in one sitting | A two-week branch |

If the slice needs a table or column that does not exist, **stop**. Go back to step 2 for the
behavior, step 3 for the picture, step 4 for the migration. A slice never invents schema on the
side.

## Existing UI

The founder may open the turn with a Stitch link, a Figma file, a component folder, or only a
mockup image saying "make it like this". Each is handled differently, and neither is a reason to
rewrite the UI.

**UI code exists (Stitch, Figma Make, v0, a `design/` folder).**

- Component structure, class names, design tokens, grid and breakpoints are **fixed**. Do not
  tidy, change framework, or drop tokens because "they are unused".
- Data comes in through one intermediate layer: `services/api` or `adapters/<resource>`. It maps
  the backend response to the exact props the UI expects; a component never calls `fetch`.
- An adapter is a pure function with one small test for the main mapping (field names, dates,
  money, errors).
- The four states (loading, empty, error, success) are built with the UI's own primitives, not a
  parallel screen.
- If the structure must change: say why, ask for approval, capture before/after, write it in the
  slice note.

**Only a mockup image or a palette exists.**

- Before the first slice, extract tokens: colour, font, size, radius, spacing, shadow,
  breakpoint. Write them to `design/tokens.md` and implement as CSS variables or the Tailwind
  theme.
- Every later screen uses tokens; no hex code scattered in components.
- The image is a layout reference, not data: four states still required, 4.5:1 contrast, works at
  360 px.

## Trial branch and production

A slice passes through three stations, in order, none skipped:

1. **Slice branch** (`slice/<B#>-<slug>`) from `main`. Push, let the host create a preview.
2. **Preview** uses its own database or schema. The slice's migration runs on preview first. Click
   every criterion, including the refusal path; paste the result into the slice note.
3. **Merge to `main`** only after preview passes and CI is green. Production deploys from `main`,
   then the step-8 smoke test runs. Previous slices re-run.

With no preview (host does not support it, or a local project): use a `staging` branch and a
separate local database, or state in the slice note that hand-testing on production is the only
way — and get approval before merging. Never reset, drop or reseed the production database to
"try again clean" (R36).

## Ask before you build

One round of at most five questions, each with a default. Ask only what changes the slice.

In idea-first mode, choose the defaults, draft the artifact, and ask only the two questions that
need the founder; the rounds below are the answers-first script.

| # | Question | Default | What it changes |
|---|---|---|---|
| 1 | Which slice are we doing now? | the top open one in the plan | the whole turn |
| 2 | Which acceptance lines prove it? | the `B#` criteria from step 2 | the test and the manual checklist |
| 3 | Does every table and column already exist? | yes; if no, stop | whether this is a build or a schema change |
| 4 | Who may do this, and who may not? | the matrix row: owner only | the authorization check and the refusal test |
| 5 | What is explicitly out of scope this turn? | everything not in the acceptance lines | scope creep |

If an answer would not change a line of code, a test or a note, do not ask it.

## Procedure

1. **Restate the slice** in one sentence, with its `B#`, its acceptance lines, its UI source
   (existing code, mockup, or none) and its non-goals. Put that sentence at the top of the slice
   note.
2. **Check the ground.** The table, column and matrix row exist. If not, stop and return to the
   step that owns them; do not patch around a missing decision.
3. **Write the check first when it can be automated.** A unit test for each branch of a business
   rule; one end-to-end test for the main path. When it cannot be automated, write the manual
   checklist now, not after the build.
4. **Build database → API → UI for that behavior only.** The handler validates input on the
   server and checks the session and role. The UI calls the endpoint; it does not import the
   database or duplicate the rule as the only check. With existing UI, data comes in through the
   adapter; with a mockup, tokens exist before the first screen.
5. **Handle the refusal path** named in step 2: wrong role, invalid input, missing row, double
   submit. A slice that only works when everything is valid is half a slice.
6. **Run the real build and test commands.** Quote the real output in the slice note. A summary
   without a command is not evidence (R6).
7. **Deploy a preview on the slice branch**, with its own database/schema, and walk every
   acceptance line by hand, as a stranger. Record what you saw, including the refusal path. Never
   point the preview at the production database.
8. **Fix within three attempts per claim.** Fingerprint the failure: same symptom, same place,
   same error. After the third, stop and run the root-cause sequence in `references/quality.md`.
   Never weaken an assertion, skip a path or change the expected output to get green (R29, R30).
9. **Merge and verify production.** Merge to `main`, run the step-6 smoke test (`/api/health`,
   one real row written and read back, clean log), the new behavior works, the previous slices
   still pass. Production is healthy before the next slice starts. Never reset/drop the production
   database (R36).
10. **Write the record.** Tick the slice in the plan, write the slice note, update `STATE.md`
    and append to `PROGRESS.md` with the real commands and results.

## Test levels

| Level | What it proves | Minimum |
|---|---|---|
| Unit | one branch of a rule | one test per branch that can fail independently |
| End-to-end | the golden path through a real build | one per slice, run against the preview |
| Manual | what a person sees and can do | every acceptance line, with the observed result |
| Regression | old slices still work | re-run the previous slices' checks before merge |

No coverage percentage is a target. A test that cannot fail is worse than no test: it costs time
and gives false confidence.

## Output shape

`docs/7-slices/slice-03-<slug>.md`:

````markdown
# Slice 03 — <behavior>

Covers: B1. Status: done. Preview: <URL>. Merged: <commit>.
UI source: <Stitch/Figma code kept + adapter | mockup → `design/tokens.md` | none>.

## One sentence

A signed-in customer can cancel their own booking up to 24 hours before it starts.

## Not in this slice

- Refunds. Rescheduling. Admin cancellation. Email confirmation.

## What changed

| Layer | Change |
|---|---|
| Database | none; `bookings.status` already exists |
| API | `POST /bookings/:id/cancel` |
| UI | cancel button on the booking page, hidden when not allowed; adapter `services/api/bookings.js` maps data into the existing props |

## Acceptance

| Criterion | How checked | Real result |
|---|---|---|
| Owner cancels >24h before start | preview, signed in as owner | status `cancelled`, page updates |
| Owner cannot cancel <24h before | preview | 409, message shown |
| Another user cannot cancel | preview, second account | 404, no row leaked |
| No session | `curl` without cookie | 401 |

## Tests

```
$ <test command>
<real output>
```

## Regression

- B1 create booking: pass, <output>
- B2 view own bookings: pass, <output>

## Decisions and assumptions

- Cancellation is a status change, not a delete; the row stays for history.
- No refund in v1; parked in `docs/backlog.md`.

## Follow-ups

- Email confirmation after cancellation (backlog).
````

## Review checklist

Before calling a slice done, read it as a reviewer:

- It does exactly the acceptance lines, no extra feature.
- Any existing UI was not rewritten; data comes in through an adapter, tokens intact.
- The refusal path is demonstrated, not assumed.
- Authorization is enforced by the server, not by hiding a button.
- Empty, loading and error states do not crash or leak internals.
- The input is validated on the server; unknown fields are rejected.
- No secret, token or real personal data is in the diff.
- The previous slices' checks still pass.
- Production is healthy after merge.
- The slice note holds the command and its real output.

## Exit criteria

- [ ] The slice covers exactly one `B#`; its note names it and the UI source.
- [ ] Existing UI kept its structure/tokens; the adapter has a test; a mockup became shared tokens.
- [ ] Every acceptance line was demonstrated on the slice-branch preview, including the refusal
      path.
- [ ] The build and test commands were run, and their real output is in the note.
- [ ] At least one automated check covers the main path, or a manual check has real output.
- [ ] The server checks session, role and ownership; a hidden button is not the control.
- [ ] The previous slices' checks were re-run and pass.
- [ ] No secret or real personal data is in the diff.
- [ ] Preview uses its own database/schema; no destructive command touched production (R36).
- [ ] The production smoke test ran after merge, and the slice is ticked in the plan.
- [ ] `STATE.md` and `PROGRESS.md` are updated.

## Hand off

- Next: the next open slice in the plan. Do not start a second slice in the same turn.
- When the plan has no open slice, step 9 writes operations from what was actually built.
- A new table or column goes back to step 2/3/4 first. A new behavior discovered mid-slice goes
  to `docs/backlog.md` unless the founder explicitly swaps it in.
- A repeated failure becomes a quality note: fingerprint, root cause, prevention.

## Common failures

| Smell | What it means | Fix |
|---|---|---|
| "Finish the backend this week" | a horizontal layer, not a slice | pick one behavior and go end to end |
| The slice grows a second feature | scope was not written down | list non-goals before building |
| Test changed to match the bug | green by weakening the check | restore the check; fix the code (R30) |
| Only the happy path is tested | refusals are where the bugs live | add the refusal lines from step 2 |
| Authorization only in the UI | the endpoint is open to anyone | server-side check in the handler |
| A new column appears mid-slice | schema was invented on the side | return to step 3/4, then migrate |
| Preview skipped, merged straight to main | no real observation before users see it | preview first, then merge |
| Flaky test retried until green | the flake is the finding | fingerprint and fix the cause |
| No slice note | the next person cannot reproduce the evidence | write the note before closing |
| Production not checked after merge | "done" is a claim, not a fact | run the smoke test on production |
| Stitch/Figma UI rewritten while wiring the API | the approved design is lost, review restarts | keep the components, add an adapter |
| Preview shares the production database | one test run deletes real rows | a separate database/schema per preview |
| Schema error found after merge | production already ran a bad migration | run the migration on preview first (R36) |
