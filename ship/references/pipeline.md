# Pipeline

Eleven stages numbered 0–11 (7 and 8 share one). The goal is a running product one person can
operate, with every decision on disk. Steps 0–6 happen once. Steps 7–8 repeat for every slice.

Who does it: **B** = the founder, **A** = the agent, **B+A** = together.

| # | Step | Who | Output |
|---|---|---|---|
| 0 | Accounts & access | B+A (two questions; accounts open at step 6) | `docs/0-intake/access.md` |
| 1 | Idea & scope + brand | B+A | `docs/1-idea/brief.md`, `docs/1-idea/brand.md` |
| 2 | Behavior | A (B approves) | `docs/2-behavior/prd.md` |
| 3 | ERD draft | A (B reads the picture) | `docs/3-erd/erd.md` |
| 4 | Database + migration + seed | A | `db/` with migrations, seed, reset |
| 5 | Safe baseline | A | `docs/5-safety/architecture.md` |
| 6 | Empty skeleton, live | A | a real URL + `docs/6-deploy/plan.md` |
| 7–8 | Vertical slice (loop) | A | code + preview URL per slice |
| 9 | Operations | A | `docs/9-ops/runbook.md` |
| 10 | Pre-launch | A | `docs/10-prelaunch/readiness.md` |
| 11 | Launch & maintain | B+A | `docs/11-launch/launch.md`, `review-*.md`, `owner-manual.md` |

**Founder effort.** Short and rare: give the idea, correct the scope, approve the deploy, approve
the launch. Everything else is the agent's, written down as an assumption and checked by a
command. An interview is optional, not the price of entry.

**Why this order.** Each step removes one kind of guessing before the next: behavior before data
(a table serves an action, not a noun); data before code (a schema change is cheapest before any
screen exists); safety before the first route (retrofit access is a rewrite); a live skeleton
before the first feature (deploy is the biggest unknown); then one behavior per slice. Skipping
forward does not remove the guess, it moves it to a place where it costs more.

**At a fork** — "I don't know", "you decide", a new feature, a technical question, a constraint —
use `references/decisions.md`. It maps the common branches to one action and the file that keeps
the answer.

---

## Step 0 — Accounts & access

**Purpose.** Record where the product will run and start version control. Accounts are opened
later, when a step first needs one — normally step 6, before the first deploy. Steps 1–5 need no
account, no platform and no hosted database.

**Two questions, one batch.** Local or online; does a Git account already exist. Defaults:
online, no account yet. The answer changes the database engine at step 4 and the deploy route at
step 6. Nothing else is asked here.

**Ownership.** Every account is opened by the founder, in the founder's name. The agent never
owns an account and never receives a password. It receives one fine-grained token, scoped to one
repository, revocable, with an expiry date, and only when it must push. Even a local project gets
Git on the machine; a remote account only adds backup, previews and a deploy trigger.

**Where it can run.** Git only stores code; a deploy platform or a CI pipeline turns it into a
URL. Confirm the intent at step 0; the exact route is step 6, once the runtime shape and engine
are known:

| Intent | Needs | Gives | Costs |
|---|---|---|---|
| Local, personal | no remote account; local Git | an app the founder can start, one click | no public URL; step 6 skips the hosted deploy |
| Local, browser-only | no remote account; local Git | static files and a browser store | no server, no shared data; the browser is the database |
| Online, Git + platform | a Git account connected to Vercel, Render, Cloudflare, Netlify or similar | push deploys, preview per branch, one-click rollback | no cost within the limit checked at step 6 |
| Online, Git + own CI | a Git account, GitHub Actions and a host of your choice | full control of the pipeline | you write and maintain the CI |
| Online, no Git | a platform account and its CLI | a live URL | no automatic previews, no CI, no one-click rollback |

A local-only project is valid; it uses local Git for history, has no production URL, and steps
9–11 use the local profile: back up and restore what holds the data, start it the way the founder
will — a launcher file, not a command — and hand over the running app. If it might go online later, step 4 keeps the engine hosted-compatible;
moving a local SQLite file to a hosted database is a migration, not a switch.

**Secrets.** Real values live only in `.env.local` (git-ignored) and the platform's secret store.
Never in chat, never under `docs/`. Each token gets an expiry and a revoke procedure.

**Output.** `docs/0-intake/access.md`: the intent, a local Git row, and the step-6 checklist —
service kind (the vendor is chosen at step 6), what is configured, where the secret lives, expiry,
how to revoke, and the date access was checked. No secret values, no email, no phone, no plan.

**Done when.** The intent is chosen and written with its cost; local Git exists with a first
commit; the step-6 account checklist exists with 2FA and a revoke step per service; no secret is
in the file.

**Procedure and question bank.** `stages/0-access.md`.

---

## Step 1 — Idea & scope + brand

**Purpose.** Agree on what is built, for whom, and what is not. Lock the visual direction so
the front end is not guesswork later.

**Output.** `docs/1-idea/brief.md`, `docs/1-idea/brand.md`, and — when a picture helps —
`docs/1-idea/system-map.md`.

**Draft first when the founder brought only an idea.** Most do. Write `brief.md` and `brand.md`
from their paragraph with the defaults, mark guesses under `## Assumptions`, and ask two
questions: what is wrong, and what must change. Run the question bank in `stages/1-idea.md` only
when the founder wants to be interviewed. A founder who supplies only an idea is not a blocker; a
silent guess is.

**In answers-first mode, ask in rounds** of at most five, each with a recommended default. Stop
when the answers stop changing the artifact: when the brief can be written completely and the
next answer would edit no line of it. A question that changes no line is dropped, not asked.

**Minimum brief.** One-sentence problem; one primary user; the job they hire the product to do;
what they do today instead; one success metric with a number and a date; at least three
non-goals; budget (default zero); who operates it after launch.

**Minimum brand.** Three reference sites the founder likes, one personality sentence, a
primary color, one font, and two hard bans. The agent derives design tokens; the front end
applies agreed rules instead of arguing about taste. In idea-first mode the agent proposes all
five and the founder corrects.

**When prose fails, build the map.** `docs/1-idea/system-map.md` at M0: actors, actions, records
and their fields as tables, three to five rows, the founder's words, no technology. Run
`scripts/check-map.sh`; step 2 raises it to M1, step 6 to M2. One question — which row is wrong?
The map is a view of the brief, not a second spec.

**Done when.** A stranger can repeat what the product does, from the brief, without asking a
question; the metric has a number and a date; no line of the brief is a feature with no user.

**Procedure and question bank.** `stages/1-idea.md`.

---

## Step 2 — Behavior

**Purpose.** Turn the idea into testable behavior **before** drawing tables.

**The distinction.** "Booking management" is a *feature*: untestable, and it does not imply
a schema. A behavior is *trigger + rule + observable outcome*.

Example:

- **B1** When a guest picks a date and party size, only time slots with enough seats are
  offered.
- **B2** When a guest confirms, the table is held for 15 minutes and released automatically
  after that.
- **B3** When two guests pick the same table and time, the second sees "fully booked", not
  an error page.

Written as Given/When/Then: *Given one 4-seat table is free at 19:00, When a guest picks
19:00 for four, Then 19:00 is selectable and 19:15 shows "fully booked".*

**Why before the ERD.** B2 forces a `hold_expires_at` column. B3 forces a uniqueness
constraint. Skip this step and the agent draws a tidy `bookings(id, name, time)`, and two
weeks later the gap appears — when real data already exists.

**Budget.** Five behaviors is the default ceiling for v1: enough to reach the metric, small
enough to build, test and demonstrate one per turn. Three to seven criteria per behavior, one
`When` per scenario. A longer list is the split, not a bigger behavior.

**Output.** `docs/2-behavior/prd.md`. The behavior list fits one screen; each behavior names the
data it implies, which seeds step 3. The rest moves to `docs/backlog.md` with a trigger to
revisit.

**Raise the map to M1.** One `Constraints` row per behavior that forbids, requires or marks a
transition, plus the `Out of scope` rows, plus the artifact links. Re-run `scripts/check-map.sh`.
The PRD is still the spec; the map is the view.

**Done when.** Every behavior has three to seven criteria, at least one unhappy path (or one
line saying why none exists), and a demo under a minute; the founder can act each one out
without asking a question.

**Procedure and question bank.** `stages/2-behavior.md`.

---

## Step 3 — ERD draft

**Purpose.** Let the founder **see** the data before it becomes a database. This is the most
reviewable step for a non-technical owner: look at the picture and point at what is wrong.

**Output.** `docs/3-erd/erd.md`: one Mermaid `erDiagram` (crow's foot; split by domain when the
picture stops being reviewable), a one-line "one row is" per table, the delete rule, and the
ownership column.

**Rules.** Every table answers at least one behavior from step 2; a table with no behavior is
deleted. No many-to-many line: each one becomes a junction table carrying its own facts. Every
relationship has a verb label and is read aloud in both directions. `scripts/check-erd.sh` is
clean. **No-data path:** when no behavior stores anything, the ERD is one line saying so, step 4
is skipped, and `STATE.md` records why.

**Hard stop.** Step 3 does not close itself. After `check-erd.sh` is clean, the six review
questions answered and the step-2 cross-check filled in, the agent shows the picture and **stops
for the founder's approval**. The line `ERD approved: <name>, <date>` in `erd.md` and
`erd_approved` in `STATE.md` open step 4; silence is `blocked_on_human`, not agreement.

**Done when.** The six review questions are answered for every table: one row is what, can it
exist alone, what happens on delete, is the fact stored twice, which behavior breaks without it,
and is it only "for later". The founder checks the answers they can; the rest are under
`## Assumptions`. Every `B#` and every role has a table/column or a written decision, and the
approval line exists.

**Procedure and question bank.** `stages/3-erd.md`.

---

## Step 4 — Database + migration + seed

**Purpose.** Choose the engine, then turn the ERD into a real database that can change, with
sample data.

**Output.** `db/README.md`, `db/migrations/0001_init.sql`, `db/seed/seed.sql`, `db/reset.sh`,
and a generated `db/schema.sql`. A non-default engine also gets an ADR. **No-data path:** when
step 3 recorded no stored data, there is no output here; skip to step 5 and record why in
`STATE.md`.

**Rules.** **Engine first.** PostgreSQL is the default; SQLite only for one device, offline or
embedded; a browser-only product uses the browser's store (IndexedDB), with the equivalents table
in `stages/4-database.md` instead of SQL files; anything else needs an ADR. The same engine runs locally and hosted — a
SQLite-now/Postgres-later plan is a migration project, not a shortcut. Version is pinned. The
first migration runs clean on an empty database; every later migration uses expand/contract
(R4). Seed is deterministic, covers every `B#`, and holds no real personal data. A **local**
database is enough here; the hosted one is provisioned at step 6 with the same engine and the
same migrations, so the schema is proven before it costs an account. The engine decides the
host: the platform → database → config table is in `free-tier.md`; a SQLite file never goes on a
host with ephemeral disk; serverless uses a pooler. After the first deploy every change is an
incremental migration; reset and drop are forbidden on real data (R36).

**Done when.** One command rebuilds the database from zero, the seed runs, two reads return the
expected rows, and the commands with their real output are in `db/README.md`. Browser-only: the
store and its indexes are created on first open, the fixture seeds it, and a reload keeps the
rows.

**Code contract.** `references/craft.md`, data layer: what the database must enforce, indexes,
soft delete, identity. It wins over a minimal-code skill on what must be present.

**Procedure and question bank.** `stages/4-database.md`.

---

## Step 5 — Safe baseline

**Purpose.** Four things that are cheap now and expensive later. This is not advanced
security.

1. No secret in git; only `.env.example`, names and empty values.
2. Database not public; a private server-side connection string, two users, least privilege.
3. Decide **who sees which row** before the first API route: roles, a per-table matrix, default
   deny, enforced on the server.
4. Validate at every boundary: one schema per input, parsed again on the server, unknown fields
   rejected.

Auth uses a maintained library; the client hides, the server decides. Five adversarial requests
(no session, another owner's id, wrong role, invalid payload, oversized field) are run and their
real output is pasted into the document.

**Deferred to step 10.** Rate limits, one alert and a cost model. An audit log, WAF or pen test is
out of scope for v1; write that down instead of pretending it exists.

**Done when.** The four points above, the matrix and the five test results are in
`docs/5-safety/architecture.md`.

**Procedure and question bank.** `stages/5-safety.md`.

---

## Step 6 — Walking skeleton, live

**Purpose.** Have a real, empty product on the internet before any feature. This is Cockburn's
**walking skeleton**: the thinnest end-to-end path through the real pipeline — build, server,
database, page — with no product features in it. It is production code and is kept, not a
prototype.

**Output.** `docs/6-deploy/plan.md` (slice list, riskiest first), a real URL, and a hosted
database with the step-4 migrations applied.

**Contents.** Repo, build and tests on every push, an `/api/health` endpoint that checks the
database (200/503), the real schema, one page reading a row from the database, **a smoke test
after every deploy** (health, one real row written and read back, clean log), every environment
variable documented, a preview per branch with its own database, production on the main branch,
the platform's free subdomain.

**Local profile.** If step 0 chose local, the skeleton is not hosted: the founder's own launch
(a double-click file) starts the app, the local database is migrated and seeded, one page reads a
row, and `git revert` is the rollback. Browser-only skips the migration step and proves the store
instead. There is no preview, no public URL and no hosted database; do not pretend otherwise.
The same slice plan still applies.

**Accounts open here.** On the hosted profile, step 0 recorded the intent only. Before creating
anything, the founder opens the remote Git and platform accounts in one sitting from the step-0
checklist, and the agent verifies access with `git ls-remote` or the platform CLI. Add the rows to
`access.md` with the date. No token is created unless the agent must push.

**Choosing the platform here.** From `references/free-tier.md`, with the brief in hand. No
default brand. Record the choice, the rejected alternative and the date the terms were checked
in an ADR (R19, R23).

**Done when.** A push shows a build in the dashboard and CI is green; the production URL answers
`/api/health` with 200; the smoke test writes and reads back one real row on production; rollback
has been exercised once; the founder has opened the URL and approved it, and the plan records the
standing approval for slice deploys.

**Raise the map to M2.** One `Services` row per thing that runs the product, with layer, real
cost, source, checked date and failure plan; re-run `scripts/check-map.sh`. A service with no
price or no failure plan is not production.

**Procedure and question bank.** `stages/6-deploy.md`.

---

## Steps 7–8 — Vertical slice (loop)

**Purpose.** Finish **one** behavior per turn, end to end from database to screen, and see it
run for real.

**One slice = one behavior from step 2.** Not "finish the back end", not "finish the front
end". **Step 7 ends at an approved preview; step 8 merges and verifies production.** One turn
does both; `STATE.md` records 7 while building and 8 while merging.

**The loop, one slice per turn.**

1. Pick the top slice in the plan. Restate its criteria.
2. Write a test for the behavior when it can be automated.
3. Build database → API → UI for **that** behavior only. With UI from Stitch/Figma, keep its
   structure and tokens and connect through an adapter; with a mockup image, extract tokens
   before the first screen.
4. Run the real build and tests, quote the real output.
5. Deploy a preview on the slice branch (its own database/schema, not production), walk every
   criterion by hand. Never reset or drop the production database to "start clean" (R36).
6. Fix or report. Merge under the step-6 approval. Run the production smoke test.
7. Tick the slice in `docs/6-deploy/plan.md`, update `STATE.md`.

**Minimum testing.** One automated smoke test (app alive, home page opens, main behavior
works) plus a manual checklist. No 90% coverage target. Previous slices' criteria are re-run,
so a new slice cannot break an old one silently.

**When it does not work.** Three attempts per acceptance claim, then stop. Repeating a patch
with the same symptom is not progress; it is drift. After the third, run the root-cause
sequence in `references/quality.md` and report. Never weaken an assertion, skip a failing path
or move the expected output to get a green build (R29, R30).

**Done when (per slice).** Every criterion of the slice is demonstrated on the preview URL;
build and tests pass with real output; the previous slices still pass; no secret in the diff;
production is healthy after merge.

**Code contract.** `references/craft.md`: API, four UI states, concurrency, money, access. Ship
wins on what must be present; a minimal-code skill such as Ponytail wins on how much to write.

**Procedure and question bank.** `stages/7-slice.md`.

---

## Step 9 — Operations

**Purpose.** Answer one question in advance: *at 2am, when the site is down, what exactly do I
type?* Operations is not a department; it is a page of instructions that works when nobody
remembers the architecture.

**Local profile.** If step 0 chose local, the runbook covers the local database file and the
one start command: back it up, restore it into a scratch copy, and write the "app will not
start" path. There is no deployed site or alert channel unless the founder added one; a local
error log replaces the error alert.

**Output.** `docs/9-ops/runbook.md`:

- environment matrix (local / preview / production) and which variable differs;
- migration procedure, including what to do when it fails halfway;
- rollback procedure with exact commands, and the time it took the last time it was run;
- backup schedule and one restore actually performed into a scratch database;
- alerts: what fires, where it lands, who reads it, and what they do first;
- who owns each piece after handover.

**Done when.** Rollback has been run for real once, under five minutes. A backup has been
restored into a scratch database successfully. No environment variable is undocumented. A
stranger has found the runbook and the rollback command without help.

**Procedure and question bank.** `stages/9-ops.md`.

---

## Step 10 — Pre-launch

**Purpose.** Know whether the product is working, and block the expensive risks.

**Conditional, on purpose.** The default project is free-tier, zero budget, no personal data.
In that case the mandatory items are the step-1 metric (counted by hand when needed), error
logging, and one alert that reaches a human. Cost, legal and analytics are written only when the
trigger below is true; doing them anyway produces four files nobody reads and a false sense of
safety.

| Item | Build it when | Otherwise |
|---|---|---|
| Measurement | the step-1 metric needs a number from the app to be read | read it by hand, note how |
| Hardening | any public write endpoint exists | still: log errors, one tested alert |
| Cost model | any service has a paid tier, or traffic can exceed a free limit | write "ceiling: 0, all free" and the date checked |
| Legal page | the app stores a name, phone, email or payment data | skip, and record that no personal data is stored |

**Output.** `docs/10-prelaunch/readiness.md`. Cost, legal and analytics detail live in its
sections, only when their item applies; a skipped item is recorded with its reason and date.

**Contents.**

- **Measurement:** count the exact metric from step 1 (for example, the share of guests who
  book without help). Without it the target is decoration.
- **Hardening:** rate limit on public write endpoints, error logging, an alert that reaches a
  human and has fired once in a test.
- **Cost:** estimate at three traffic tiers, compared with the approved ceiling. Numbers are
  looked up and dated, never recalled (R17).
- **Legal:** collecting names and phone numbers requires a policy page and consent. Record
  `TODO(verify: current regulation)` and look it up at the time, never assume.

**Done when.** Every item is either built or explicitly skipped with the reason and the date;
the alert has been tested; if anything is paid, cost is under the approved ceiling.

**Procedure and question bank.** `stages/10-prelaunch.md`.

---

## Step 11 — Launch & maintain

**Purpose.** Open deliberately, then keep it alive.

**Output.** `docs/11-launch/launch.md`, `docs/11-launch/review-YYYY-MM.md`,
`docs/11-launch/owner-manual.md` — a **one-page owner manual**: how to change opening hours, how
to cancel a booking.

**Local profile.** If step 0 chose local, launch means the founder starts using the app: run
the local smoke test, confirm the start and backup commands, and hand over the owner manual.
The production gates apply only when the project goes online; record that choice.

**Done when.** The smoke test has been run against production with the result recorded; every
behavior from step 2 is either shipped or deferred in writing; there is a go/no-go date and
a named owner for the first two weeks.

**Maintenance.** One review per month with numbers, not adjectives. Every incident gets one
prevention action with an owner and a deadline.

**Optional parts.** Never skip the launch checklist. Skip monthly reviews until real users
exist. Skip the owner manual only if someone else is operating the product.

**Procedure and question bank.** `stages/11-launch.md`.
