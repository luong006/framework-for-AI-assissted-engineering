---
name: Ship 11 — Launch and maintain
description: Step 11 of the pipeline. Open deliberately with a go/no-go decision, a production smoke test and a named owner for the first two weeks, then keep the product alive with a monthly review and a one-page owner manual. Load when STATE.md is at step 11, at each monthly review, or after an incident.
---

# Step 11 — Launch and maintain

Launch is a decision, not a button. The product already runs; the question is whether it is ready
for people who are not you. After launch, the work changes from building to keeping it alive and
choosing what to build next from real numbers.

**Local profile.** If step 0 chose local, launch means the founder starts using the app: run the
local smoke test, confirm the start and backup commands, and hand over the owner manual. The
production gates apply only when the project goes online; record that choice.

## Load when

- `docs/STATE.md` has `step: 11`.
- `docs/10-prelaunch/readiness.md` is complete and the alert has been tested.
- A monthly review is due, or an incident needs a prevention action.

## Inputs

- `docs/2-behavior/prd.md` — every `B#`, to audit what shipped and what was deferred.
- `docs/6-deploy/plan.md` — the run location (public URL or local) and the slice status.
- `docs/9-ops/runbook.md` — rollback, backup, alerts and owners.
- `docs/10-prelaunch/readiness.md` — metric, cost ceiling, legal decision, alert test.
- `docs/7-slices/*.md` — evidence that each shipped behavior works.
- The founder's list of first users and the support channel.

## Launch is a go/no-go decision

Do not launch because the date arrived. Launch because these are true:

| Gate | Passes when |
|---|---|
| Smoke test | production health, sign-in, main behavior and refusal path all work |
| Alert | one alert reached a human in a test, with the time recorded |
| Rollback | performed once; the command is in the runbook and takes under five minutes |
| Backup | restored once into a scratch database, verified |
| Behavior audit | every `B#` is shipped with evidence or deferred with a reason |
| Ownership | a named person owns the first two weeks and the support channel |
| Legal | privacy and consent are done, or "no personal data" is recorded |
| Cost | inside the approved ceiling, or explicitly approved |

One failed gate means **no-go**, with a blocker, an owner and a date. A soft launch to five users
is still a launch; it is not a reason to skip the gates.

## Ask before you build

At most five questions in one round, each with a default. Ask only what changes the launch.

In idea-first mode, choose the defaults, draft the artifact, and ask only the two questions that
need the founder; the rounds below are the answers-first script.

| # | Question | Default | What it changes |
|---|---|---|---|
| 1 | What is the go/no-go date, and who decides? | the next weekday morning, the founder | the launch record |
| 2 | Who owns the first two weeks, including weekends? | the founder, with the agent on call | the support plan |
| 3 | Where do users ask for help? | one email address plus one chat | the support channel |
| 4 | What triggers an immediate rollback? | data loss, auth broken, payments wrong, site down | the rollback rule |
| 5 | Who are the first five to ten users, and how are they invited? | people the founder already knows | the soft-launch list |

Unknown answers go under `## Assumptions` in `launch.md`. Never launch with "we will see how it
goes" as the owner.

## Procedure

1. **Audit every behavior.** For each `B#`: shipped (with a slice note and a preview check) or
   deferred (with a reason and a backlog entry). No silent gaps.
2. **Run the production smoke test.** `/api/health`, sign-in, the main behavior, one refusal path,
   and one read after a write. Record the real output, not "looks good".
3. **Check the launch prerequisites**: domain and TLS, backup schedule, alert delivery, runbook
   reachable, legal page, support channel, status page if used, metric visible.
4. **Hold the go/no-go.** Read the gates aloud. Write the decision, the date and the owner. If
   no-go, write the blockers with owners and dates and stop.
5. **Launch quietly.** Invite five to ten real users first. Watch errors, alerts and the metric
   for 24 hours before announcing widely.
6. **Run the first-week rhythm.** Once a day: health, error log, backup result, new feedback,
   metric. Once after 48 hours: a short written check with numbers.
7. **Write `docs/11-launch/launch.md`** with the decision, the evidence and the first-two-weeks
   plan.
8. **Write the one-page owner manual.** The five tasks the founder will actually do: change
   opening hours or content, cancel or refund a booking, add a user, export data, and who to
   contact when it breaks. One page, exact clicks or commands.
9. **Schedule the first monthly review** and put it on the calendar, not in a wish list.
10. **Hand over the accounts.** The founder owns the domain, host, database, email and Git
    remote. The agent's access is scoped and revocable. Record where each credential lives, never
    the credential itself.
11. **At each monthly review, scan for shortcuts.** Grep the code for `shortcut:` markers and
    list the count in the review. One with no upgrade trigger is rot: fix it now, or write the
    trigger and the ceiling it names (see `craft.md`).

## Output shape

`docs/11-launch/launch.md`:

````markdown
# Launch

Decision: go. Date: <date>. Owner, first two weeks: <name>.
Production: <URL>. Support: <channel>.

## Behavior audit

| B# | Status | Evidence | Deferred reason |
|---|---|---|---|
| B1 | shipped | `docs/7-slices/slice-01.md`, preview check | |
| B2 | shipped | `docs/7-slices/slice-02.md` | |
| B3 | deferred | | not needed for first ten users; backlog |

## Gates

| Gate | Result | Evidence |
|---|---|---|
| Smoke test | pass | <commands and output> |
| Alert | pass | fired <date>, noticed in <time> |
| Rollback | pass | <command>, <duration> |
| Backup restore | pass | restored <date>, <row counts> |
| Legal | pass / not applicable | <file or "no personal data"> |
| Cost | pass | <amount> under ceiling <amount> |

## Launch checklist

- [ ] Domain and TLS valid
- [ ] `/api/health` green on production
- [ ] Backup ran and is readable
- [ ] Alert reaches <name>
- [ ] Runbook link sent to <name>
- [ ] Privacy page live or not needed
- [ ] Support channel open
- [ ] Metric visible
- [ ] First users invited: <count>

## First two weeks

| Day | Check | Owner | Result |
|---|---|---|---|
| 1 | smoke test, errors, backup | <name> | |
| 2 | feedback calls, metric | <name> | |
| 7 | written check with numbers | <name> | |
| 14 | go wider or fix first | <name> | |

## Rollback triggers

- Data loss or corruption.
- Sign-in broken for everyone.
- Payments charged wrong.
- Site down for more than <minutes>.

## Owner manual

`docs/11-launch/owner-manual.md` — five tasks, one page.

## Assumptions

- <default taken, and what would change it>
````

`docs/11-launch/review-YYYY-MM.md`:

````markdown
# Review — YYYY-MM

## Numbers

| Metric | This month | Last month | Target |
|---|---|---|---|
| <step-1 metric> | | | |
| Errors / incidents | | | |
| Cost | | | |

## What happened

- <incident or change, with a date>

## Decisions

- <keep, fix, stop, or build next> — because <number>.

## Prevention actions

| Action | Owner | Due | Done |
|---|---|---|---|

## Deferred work

- `shortcut:` markers in the code: <N>, <M> with no upgrade trigger. Fix or write the trigger.

## Next month

- One behavior to build, from `docs/backlog.md`, with its `B#`.
````

## Exit criteria

- [ ] Every `B#` is shipped with evidence or deferred with a reason.
- [ ] The production smoke test was run and its real output recorded.
- [ ] The go/no-go decision, date and first-two-weeks owner are written.
- [ ] Every launch gate passed, or a no-go is recorded with blockers and dates.
- [ ] The owner manual covers the five tasks the founder will actually do.
- [ ] Accounts belong to the founder; agent access is scoped and revocable.
- [ ] The first monthly review is scheduled.
- [ ] The support channel is open and named.
- [ ] Rollback triggers are written, not implied.

## Hand off

- After launch, the loop is: read the metric → choose one behavior → run steps 2, 3/4 if the
  data changes, then 7–8 → review again next month.
- Every incident adds one prevention action with an owner and a date; the next review checks it.
- A host, database or personal-data change reopens step 9/10 before the change, not after.
- Monthly reviews may be skipped only until real users exist. The launch checklist is never
  skipped.

## Common failures

| Smell | What it means | Fix |
|---|---|---|
| Launching because the date arrived | the gates were not read | hold the go/no-go and record blockers |
| Big-bang announcement | no feedback before scale | invite five to ten users first |
| No named owner for two weeks | incidents land on nobody | name one person, including weekends |
| Smoke test "looks fine" | no evidence | run the commands and paste output |
| Alert tested only in staging | production routing is unproven | fire it on production |
| Metrics are page views | the step-1 decision is not measured | count the exact metric |
| Monthly review is adjectives | no decision follows | three numbers, one decision, one action |
| Incident closed with no prevention | it repeats | one action, owner, due date |
| Owner manual is missing | the founder cannot operate alone | five tasks, one page |
| Accounts in the agent's name | the founder does not own the product | transfer ownership, revoke access |
| Building features before stability | incidents and features compete | fix the alerts and backups first |
