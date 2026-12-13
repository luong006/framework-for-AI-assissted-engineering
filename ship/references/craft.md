---
name: Ship — App craft
description: What "correct code" means for one slice — the API contract, the UI states, concurrency, money and the accessibility floor. Load at step 4 and every slice (7–8), together with the ERD and safety files.
---

# App craft

A stage file says what to build and when to stop. This file says what good code looks like when
it is built, so slice 1 and slice 12 are the same product. It is deliberately vendor-neutral: the
framework's own convention wins over any folder name here.

## When this loads

- Step 4, before the first migration: the data rules.
- Every slice in step 7–8: the API and UI contracts.
- A bug that "works on my machine" or a feature that behaves differently on two screens.

## The ladder

The best code is the code never written. Solve the whole slice with the least new code, then
prove it. This is the smallest-complete-change rule: lazy about the solution, never about the
change.

**Scope first.** Read the slice and the code it touches. List every place the change must reach:
callers, tests, fixtures, config, exports. Check what it could break for a user: data it would
destroy or expose, a caller that stops working. That is scope; extra features are not.

Take the first rung that fully works:

| Question | Owner |
|---|---|
| Must this exist at all? | the behavior list (`prd.md`) |
| Is it already in this repo? | the ladder |
| Does the standard library or the platform do it? | the ladder |
| Does an installed dependency do it? | the ladder |
| Can it be one line a reader gets at a glance? | the ladder |
| Otherwise: the minimum that works | the ladder |
| What must still be true when it ships? | this file |

- **Finish the change, not just the feature.** Be lazy about the solution, never about the
  change itself: update every caller, test and fixture it breaks.
- **No speculative code.** No abstraction, wrapper, type conversion, option, config, boilerplate
  or "for later" code nobody asked for. Deletion beats addition.
- **The shortest working diff wins**, once you know everything it must touch. A one-liner that
  needs decoding is not short.
- **Between two options of equal size, take the one correct on the edge cases.**
- **Bug fix: grep every caller of the function you touch, then fix the root cause once in the
  shared code.** A fix in one caller leaves the same bug in the others.
- **Code you move or merge keeps its error handling and validation.**
- **Comment only the why the code cannot show**, in one line.
- **New non-trivial logic leaves one small test**, or an assert-based self-check: a branch, a
  loop, a parser, money, security, or a whole new script.

**Never cut:** validation at a trust boundary, error handling that prevents data loss, security,
accessibility, or anything the founder asked for. The ladder never removes these; it only
decides how little code makes them true. **Ship decides what must exist; the ladder decides how
little code makes it exist.** When a minimal-code skill such as Ponytail is installed, it
follows the same ladder; record it in `skills/lock.md` and let this file own what must be present.

**A deliberate shortcut is written down.** When you cut a real corner with a known ceiling — a
global lock, an O(n²) scan, a naive heuristic — leave one comment: `shortcut: <the ceiling>,
<when to upgrade>`. One with no upgrade trigger is rot: the monthly review at step 11 collects
them and flags the ones that will never be revisited.

End the turn with what was skipped or not checked. That line goes under `## Assumptions` in the
slice note, or into `blocked_on_human` when only the founder can clear it. A silent shortcut is
the one failure every ruleset agrees on.

## Order of work

1. Read the slice's acceptance lines and its refusal path aloud.
2. **Data first.** If the slice needs a column, table or constraint, stop: update the ERD at
   step 3 and the migration at step 4 before writing a route.
3. **Rule next.** Write the one business function and its unit test. No UI yet.
4. **Route then.** Parse input once, check role and ownership, call the rule, shape the response.
5. **Screen last.** Build the four states and one primary action.
6. **Prove it.** Run the real build and tests, walk the preview, paste the output.

Never start with the screen. A screen built before the rule hides the mismatch behind UI.

## One slice, one shape

Every slice has the same five parts, whatever the framework:

| Part | Written where | Test |
|---|---|---|
| Route and method | slice note | request returns the documented status |
| Input schema | shared between form and handler | unknown field rejected |
| Authorization | session → role → ownership | another user gets 404 |
| Business rule | one function, named after the behavior | one unit test per branch |
| Screen state | loading, empty, error, success | each state observed on preview |

If a slice cannot fill this table, it is not one slice yet. A slice that stores nothing keeps
the route, the four screen states and the test; its note names which parts are absent and why —
usually the data write and the authorization row, not the input or the rule. Do not invent a row
to fill the table.

## API contract

- **URLs are nouns, plural, lowercase.** `GET /bookings`, `POST /bookings`. An action that is not
  CRUD may be a sub-resource: `POST /bookings/:id/cancel`. Never `POST /cancelBooking`.
- **Ids are opaque strings** in the URL and the JSON. Never expose a sequential integer if the id
  is also a permission token; use the row's uuid.
- **Input is parsed once, on the server, into a typed value.** The handler receives the parsed
  value, not the raw body.
- **Unknown fields are rejected**, so a request cannot set `owner_id`, `role` or `price`.
- **Money crosses the wire as integer minor units** plus a currency, or as a decimal string.
  Never a float, never a formatted string with a symbol.
- **Time crosses the wire as ISO-8601 UTC** (`2026-12-11T09:00:00Z`). Formatting for a person is
  the client's job.
- **Lists are paginated.** Default 20, maximum 100, with a stable sort (`created_at, id`). An
  endpoint that can return every row is a production incident waiting for data.
- **A response never includes a field the caller may not see.** Filtering happens in the query,
  not in the template.

## Status codes

| Code | When | Body |
|---|---|---|
| 200 | read or update succeeded | the resource or a result object |
| 201 | created | the new resource plus its id |
| 204 | deleted, nothing to return | empty |
| 400 | validation failed | field errors |
| 401 | no session or expired | one generic message |
| 403 | signed in, wrong role | no detail about the resource |
| 404 | missing, or exists but not yours | identical to missing on purpose |
| 409 | conflict: duplicate, wrong state, stale version | the rule that failed |
| 429 | rate limited | retry-after |
| 500 | unexpected | request id only, never a stack |

Two rules that prevent most client bugs: **404 for "not yours"** (not 403, which confirms the row
exists), and **409 for a state conflict** (not 400, which says the input was malformed when it was
not).

## Error shape

One shape, every endpoint, every environment:

```json
{
  "error": {
    "code": "validation_failed",
    "message": "The time is already taken.",
    "fields": { "time": "Choose another time." },
    "request_id": "req_01H..."
  }
}
```

- `code` is stable and machine-readable; the UI may switch on it.
- `message` is written for the person, in the product's language.
- `fields` appears only for validation, keyed by the input name the form uses.
- `request_id` is generated at the edge, logged with the event, and shown to the user only when
  they need to report a failure.
- No stack trace, SQL, table name, host name or secret ever appears here. A 500 carries the code
  and the id, nothing else.

## Concurrency and money

These are the two places where "it worked when I clicked" is not evidence.

- **Never check then insert.** Two requests can both pass the check. A double booking, a duplicate
  order or a reused coupon is prevented by a database constraint (unique index, exclusion
  constraint) or a transaction with a stated isolation level — not by an `if` in the handler.
- **Name the invariant and its enforcement.** "One confirmed booking per slot" lives in a unique
  index on `(resource_id, starts_at) WHERE status = 'confirmed'`, or in a serializable
  transaction. Write which one in the slice note.
- **One business action, one transaction.** Create the order and its lines together, or neither.
  Never call an external API inside the transaction.
- **Retries are idempotent.** A retried create either finds the existing row or takes an
  idempotency key. The submit button is a hint, not a control.
- **Money is integer minor units in the database, in the API and in the test.** A percentage is
  computed in integer arithmetic or with a documented rounding rule. The total is derived from
  the lines unless a measured reason says otherwise.
- **A price on a line is a snapshot.** It is the price at the moment of the action, copied, not a
  join to today's product row.

## UI contract

Every screen that shows data has **four states**, and the slice note names them:

| State | What the person sees | Failure it prevents |
|---|---|---|
| Loading | a skeleton with the final layout, or a short label | layout shift, blank flash |
| Empty | what to do next, in one sentence | "is it broken?" |
| Error | what failed and one retry action; no internal text | a dead end |
| Success | the data, one primary action | ambiguity |

- **Forms** disable the submit control while pending, keep everything the person typed on error,
  show messages next to the field, and focus the first invalid field.
- **The server error wins.** A client check is for speed; the message shown is the server's,
  mapped by `fields`.
- **No optimistic write without a rollback.** If the UI updates before the server answers, it must
  restore the previous value on failure.
- **One primary action per screen.** Secondary actions are quieter; destructive ones ask once.
- **Copy uses the founder's words**, not database words. "Booking", not "reservation entity".
- **Dates and money are formatted once**, in a shared helper, in the product's locale and the
  user's timezone. Two formatters is how a page shows two answers.
- **The console is clean** in production: no errors, no warnings, no secret in the bundle.

## Existing UI

When the founder brings UI code from Stitch, Figma Make, v0 or a mockup image, that UI is a
source, not a draft to tidy up.

- **Do not rewrite the original UI.** Do not change component structure, rename classes, drop
  design tokens, or "clean it up" by rebuilding. Grid, spacing, typography and breakpoints stay.
- **Connect through an adapter.** Server data goes through `services/api` or
  `adapters/<resource>`, which maps the response to the props the UI already expects. Components
  never call `fetch` and never know the JSON shape. An adapter is a pure function with one small
  test for the main mapping.
- **Tokens first, screens second.** For a mockup image, extract colour, font, radius, spacing and
  shadow into CSS variables or the Tailwind theme, write them to `design/tokens.md`, then build
  every screen from tokens. No hex codes scattered in components.
- **All four states still exist.** A mockup usually shows success only; add loading, empty and
  error with the UI's existing primitives, not a parallel screen.
- **Conflict goes in the adapter.** The API returns `snake_case` and the UI expects `camelCase`:
  change the adapter. Do not change the API to fit the UI, and do not change the UI to fit the API
  without asking.
- **Breaking the structure is a decision.** If the original layout must change: say why, ask for
  approval, capture before/after, and write it in the slice note.

## Accessibility floor

Not a full audit; the part that is cheap and embarrassing to skip.

- Every input has a visible `<label>` tied by `for`/`id`. A placeholder is not a label.
- Every action is reachable and operable by keyboard, with a visible focus ring.
- Use a `<button>` for actions and an `<a>` for navigation. A clickable `<div>` is neither.
- Text contrast at least 4.5:1; never colour alone to carry meaning.
- Images that carry meaning have `alt`; decorative ones have `alt=""`.
- The page declares `lang`, and the layout works at 360 px wide without horizontal scroll.
- Tap targets at least 44×44 px.
- An error is announced, not only painted: `role="alert"` or a live region.

## Data layer

- **The database enforces what must never happen.** A business rule that can be a `UNIQUE`,
  `CHECK`, `NOT NULL` or foreign key belongs there, not only in the handler.
- **Index the queries that exist.** The visibility filter (`owner_id`/`tenant_id` plus the sort
  column) is a known query; index it. No speculative index.
- **Soft delete changes uniqueness.** `email UNIQUE` plus `deleted_at` blocks a returning user.
  Use a partial unique index `WHERE deleted_at IS NULL`, or anonymise on delete. Decide and write
  it in the ERD.
- **Emails are stored lowercase** (or compared with `lower()`), or the same person registers twice.
- **A hosted auth provider owns identity.** Store its subject as `owner_id text`; do not mirror a
  password column, and do not create a `users` table unless a behavior needs profile data.
- **Pooled connections for serverless.** A serverless function opens a connection per instance;
  use the host's pooler and a small pool, or the database runs out under no load at all.
- **A SQLite file never goes on a host with ephemeral disk.** Render, Vercel and Workers wipe the
  disk on every restart; SQLite there is lost data. Use hosted Postgres, or D1 if the product
  accepts SQLite with limits. The choice table is in `references/free-tier.md`.

## Slice budget

A smell detector, not a golf score. Split the slice when any of these is true:

- it covers more than one `B#`, or touches more than one screen;
- it adds a table or changes a column (go back to step 3/4 first);
- the diff has no test and no manual check with output;
- it needs more than one new dependency without an ADR;
- the reviewer cannot hold the change in one sitting.

Line counts are not a target. A 40-line slice with a test beats a 4-line slice with a hidden
assumption.

## Definition of done

- [ ] The behavior's acceptance lines and refusal path were demonstrated, with real output.
- [ ] Build, type check, lint and tests ran; the real output is in the slice note.
- [ ] The four screen states exist and were seen on the preview.
- [ ] Any existing UI kept its structure and tokens; data comes in through a tested adapter.
- [ ] A mockup image became `design/tokens.md`; no hex code is scattered in components.
- [ ] The server re-validates, checks the role and filters by owner; another user gets 404.
- [ ] The invariant that must never break is enforced by the database, and the note says where.
- [ ] Money is integer minor units; time is UTC on the wire; formatting is one helper.
- [ ] The page works at 360 px and by keyboard; labels, focus and contrast pass.
- [ ] No secret, token or real personal data is in the diff or the bundle.
- [ ] The console is clean and no request returns an untracked 500.
- [ ] The previous slices still pass.
- [ ] What was skipped or not checked is written down.

## Common failures

| Smell | What it means | Fix |
|---|---|---|
| `200 { "success": false }` | the client cannot tell success from failure | use the status code and one error shape |
| A different error shape per endpoint | every screen needs its own parser | one shape, one helper |
| `403` for another user's row | it confirms the row exists | `404`, same as missing |
| Check-then-insert for a unique rule | two requests both pass | a unique index or a transaction |
| A retried create makes a duplicate | the submit button is not a control | idempotency key or unique constraint |
| `parseFloat` on money | rounding drifts | integer minor units, one formatter |
| A list endpoint with no limit | it works until the data grows | paginate, stable sort |
| One query per row in a list | the page slows down as data grows | join or batch |
| Loading state is a blank page | the person thinks it is broken | skeleton with the final layout |
| Error shows the raw exception | internals leak and the person cannot act | friendly message plus request id |
| Validation only in the form | `curl` bypasses it | same schema on the server |
| `div` with `onClick` | keyboard and screen readers cannot use it | `button` or `a` |
| Submit stays enabled | double submit creates two rows | disable while pending; unique constraint behind it |
| Two date formatters | the same row shows two times | one helper, one timezone rule |
| A secret in the client bundle | anyone can read it | server-only variable, rotate |
| Rewriting Stitch/Figma UI "to be clean" | the approved design is lost, one rebuild wasted | keep the components, add an adapter |
| `fetch` inside a component | the UI knows the API shape, the backend is hard to change | move it to `services/api`/`adapters` |
| One hex code per screen | six different blues | tokens in `design/tokens.md` |
| The mockup only has the success state | loading and error break the layout | add the other three with existing primitives |
