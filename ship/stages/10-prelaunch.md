---
name: Ship 10 — Pre-launch
description: Step 10 of the pipeline. Decide which of four pre-launch items actually apply — measurement, hardening, cost, legal — build only those, and prove the alert reaches a human. Load when STATE.md is at step 10, before launch.
---

# Step 10 — Pre-launch

The purpose is narrow: know whether the product is working, and block the expensive risks. It is
not a security programme, a legal department or a growth stack.

The default project is free-tier, zero budget and stores no personal data. For that project the
mandatory items are **the step-1 metric (counted by hand when the app cannot produce it), error
logging, and one alert that reaches a human**. A paid-cost model and a legal page are built only
when their trigger is true. Writing all four anyway produces files nobody reads and a false sense
of safety.

**Local profile.** If step 0 chose local, the alert is a local error log or a message to the
founder; the cost is 0; measurement, input validation and the legal trigger still apply.

## Load when

- `docs/STATE.md` has `step: 10`.
- A public write endpoint is added after launch.
- The product starts storing a name, phone, email or payment data.
- A service gains a paid tier, or traffic can exceed a free limit.
- Before launch, always: the alert and logging check is not optional.

## Inputs

- `docs/1-idea/brief.md` — the metric, the target and the approved cost ceiling.
- `docs/2-behavior/prd.md` — which `B#` the metric depends on.
- `docs/5-safety/architecture.md` — public paths, personal data, validation and roles.
- `docs/6-deploy/plan.md` — services in use and the free tier checked at step 6, or the
  local-only decision.
- `docs/9-ops/runbook.md` — the alert channel and who reads it.
- Current dashboards and invoices, not memory, for usage and price.

## The four items and their triggers

| Item | Build it when | Otherwise |
|---|---|---|
| **Measurement** | the step-1 metric needs a number only the app can produce | count it by hand, write how and how often |
| **Hardening** | any public write endpoint exists | still: log errors and test one alert |
| **Cost model** | any service has a paid tier, or traffic can exceed a free limit | write "ceiling: 0, all free", with the date checked |
| **Legal page** | the app stores a name, phone, email, payment or health data | skip, and record that no personal data is stored |

A skipped item is a decision, not an omission. Write the reason and the date next to it.

## Ask before you build

At most five questions in one round, each with a default. Ask only what changes an item's status.

In idea-first mode, choose the defaults, draft the artifact, and ask only the two questions that
need the founder; the rounds below are the answers-first script.

| # | Question | Default | What it changes |
|---|---|---|---|
| 1 | What exact number proves the step-1 metric? | the metric as written, counted by hand | whether measurement is built |
| 2 | Is there any public write endpoint — form, booking, sign-up, upload? | yes, if the product has a form | hardening applies |
| 3 | Does any service have a paid tier, or can the success metric exceed a free limit? | no | cost model applies |
| 4 | Does the app store a name, phone, email, payment or health detail? | no | legal page and consent apply |
| 5 | Who receives the alert, and where? | the founder, by email plus one chat | the only mandatory alert |

If personal data is in scope, ask a follow-up: which country's rules apply. Record
`TODO(verify: current regulation)` and look it up at the time, never assume (R17).

## Procedure

1. **Fill the decision table** in `docs/10-prelaunch/readiness.md`: build or skip, reason, date,
   and the trigger that would change the answer.
2. **Measurement, if it applies.** Name the event, the denominator, the source and the query.
   Count the exact metric, not a proxy. Keep it minimal: one event and one query are enough.
   Never put a name, email or free-text note into analytics.
3. **Hardening, at least the floor.** If a public write endpoint exists, rate-limit it on the
   server; in every case, log errors with a request id and no secret, cap field sizes, and
   return generic errors. A client-side limit is not a limit.
4. **Test the alert.** Fire it for real, confirm it arrived, who saw it, and how long it took.
   An alert nobody received is a decoration.
5. **Cost, when it applies.** Estimate three tiers: today, the success metric, and ten times the
   success metric. List each service, its free limit, the dated source and the monthly cost
   above it. Compare with the approved ceiling. Anything above it needs the founder's explicit
   approval.
6. **Legal, when it applies.** A privacy page that says what is collected, why, how long it is
   kept, who can see it, and how to ask for deletion. Consent where the law requires it. Cookies
   only if used, and only after consent when required. `TODO(verify: current regulation)` stays
   until it is checked.
7. **Check the logs for leaks.** No password, token, full card number, health note or connection
   string. Errors may include an id, not the payload.
8. **Read the result as the founder.** Can they say, in one sentence, whether the product is
   working, what it costs, and who gets told when it breaks?
9. **Write `readiness.md`**, update `STATE.md` and `PROGRESS.md`, and list open
   `TODO(verify: …)` items as blockers if they affect launch.

## Output shape

`docs/10-prelaunch/readiness.md`:

````markdown
# Pre-launch readiness

Covers: B1–B<last>, every behavior in `docs/2-behavior/prd.md`. Reviewed: <date>. Approved ceiling: <amount or 0>.

## Decisions

| Item | Applies? | Reason | Evidence or file | Date |
|---|---|---|---|---|
| Measurement | yes | the metric needs in-app bookings | § Measurement | <date> |
| Hardening | yes | public booking endpoint | below | <date> |
| Cost | no | all services free at the success metric | below | <date> |
| Legal | yes | stores name and phone | § Legal | <date> |

## Measurement

- Metric: <the exact number from step 1>.
- Event: <name>, when it fires, from which page.
- Denominator: <what it is divided by, if a rate>.
- Query or dashboard: <link or SQL>.
- Cadence: <daily or weekly>. Decision it informs: <one sentence>.

## Hardening

- Rate limit: <endpoint, limit, window, server-side>.
- Error log: <where>, includes request id, excludes secrets and payloads.
- Alert: <symptom, threshold, channel, person>.
- Alert test: <date>, fired at <time>, noticed in <duration>, by <name>.
- Input limits: <max lengths, file size>.

## Cost

- Today: <amount/month>. At success metric: <amount>. At 10×: <amount>.
- Free limits used: <service, limit, source, date>.
- Above the ceiling: <what would trigger it, and who approves>.

## Legal

- Personal data stored: <list or "none">.
- Privacy page: <URL or "not needed">.
- Consent: <where>.
- Retention and deletion: <how>.
- Regulation checked: <name, date> or `TODO(verify: …)`.

## Open items

- [ ] <owner> — <item> — <due date>
````

## Exit criteria

- [ ] Every one of the four items is either built or explicitly skipped with a reason and date.
- [ ] The metric has a real source, a query and a cadence, or a written manual method.
- [ ] Public write endpoints are rate-limited on the server.
- [ ] Errors are logged with a request id, and logs contain no secret or personal data.
- [ ] One alert was fired in a test, reached a named human, and the time to notice is recorded.
- [ ] Cost is estimated at three tiers with dated sources, or written as ceiling 0 with the date.
- [ ] Anything above the approved ceiling has explicit approval.
- [ ] If personal data is stored, a privacy page, consent and a deletion path exist; if not, that
      is recorded.
- [ ] `TODO(verify: …)` items that affect launch are listed as blockers.
- [ ] The founder can state whether the product works, what it costs and who is alerted.

## Hand off

- Step 11 uses this file for the go/no-go decision and the launch checklist.
- The monthly review reads the same metric and alert history; it does not invent new numbers.
- A new public endpoint reopens hardening. A new personal-data field reopens legal.
- A paid tier or a limit crossed reopens the cost model before the next invoice, not after.

## Common failures

| Smell | What it means | Fix |
|---|---|---|
| Four files because the template had four | work without a trigger | skip with a reason and a date |
| Analytics counts page views | vanity, not the step-1 metric | count the decision the brief named |
| Alert configured, never fired | delivery is unproven | fire it, record who saw it |
| Rate limit only in the browser | the endpoint is open | enforce on the server |
| Error log stores the request body | passwords and personal data leak | log an id, not the payload |
| Cost copied from a blog | the number is stale | look it up, date it, link it |
| Legal text copied from another country | the wrong obligations | `TODO(verify)` and a local check |
| "We may need the data later" | collecting personal data without a use | do not collect it |
| Launch blocked by an unverified TODO | a guess became a gate | verify or explicitly accept the risk |
| Measurement added after launch | no baseline | add it before the first user, or record the start date |
