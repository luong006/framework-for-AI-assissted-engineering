---
name: Ship 9 — Operations
description: Step 9 of the pipeline. Write the page a tired person can follow at 2am: environments, deploy, migration failure, rollback, backup and restore, alerts, and who owns each part. Load when STATE.md is at step 9, after an infrastructure change, or after an incident.
---

# Step 9 — Operations

Operations is one question: **at 2am, when the site is down, what exactly do I type?** It is not
a department and not a monitoring project. It is a page of instructions that still works when
nobody remembers the architecture.

If the runbook has never been used, it is a draft. This step makes it real by running the two
risky procedures once: rollback and restore.

**Local profile.** If step 0 chose local, there is no deployed site. The runbook covers the local
database file, the one start command, backup and restore into a scratch copy, and the "app will
not start" path. A local error log replaces the alert channel unless the founder added one. Keep
the backup, restore and start-command checks; the hosted-deploy and alert criteria below apply
to the hosted profile.

## Load when

- `docs/STATE.md` has `step: 9`.
- The host, database, domain, deploy process or alert channel changes.
- An incident happened. The runbook is updated in the same week, not "later".

## Inputs

- `docs/6-deploy/plan.md` — the commands, URLs, environment variables and slice list that
  actually exist.
- `docs/5-safety/architecture.md` — who may access what, and the database connection rule.
- `db/README.md` — engine, migration command, backup notes.
- `docs/7-slices/*.md` — what was built and which checks already exist.
- Access to the host dashboard and the database console (hosted profile), or the project folder
  on this machine (local profile), held by the founder.

## What a runbook is for

| It is | It is not |
|---|---|
| Exact commands, copy-pasteable | A description of the architecture |
| Ordered by symptom: "site down" first | A list of every tool the team uses |
| Tested at least once | A promise that someone will figure it out |
| One page, with links to detail | A wiki with eleven nested pages |
| Written for a tired person | Written for the person who built it |

The test is simple: hand it to the founder, or to a stranger who has only the runbook, and say
nothing. If they cannot find the rollback
command, the runbook is not done.

## Ask before you build

At most five questions in one round, each with a default. Ask only what changes a procedure.

In idea-first mode, choose the defaults, draft the artifact, and ask only the two questions that
need the founder; the rounds below are the answers-first script.

| # | Question | Default | What it changes |
|---|---|---|---|
| 1 | Who is the first person to look when something breaks? | the founder | contacts and alert routing |
| 2 | Where should an alert land? | email plus one chat channel | alert configuration |
| 3 | How long may the site be down before it is an emergency? | one hour | alert thresholds and escalation |
| 4 | If data is lost, how much may disappear? | at most one day | backup frequency and restore target |
| 5 | Who may approve a restore or a destructive action? | the founder, explicitly | the approval step in the runbook |

Unknown answers go under `## Assumptions` in the runbook with the safe default. Never assume
"someone will notice"; an alert that reaches nobody is not an alert.

## Procedure

1. **Write the environment matrix.** Local, preview, production: which variable differs, which
   database, which URL, which secret store. Names only, never values.
2. **Write the deploy procedure.** Who deploys, from which branch, which command, what to check
   after, and how to confirm the running version.
3. **Write the migration procedure**, including the halfway failure. Before: backup and a
   reversible plan. During: one migration at a time. After: verify the schema and a read. If it
   fails halfway: stop writes if needed, restore or roll forward, never re-run blindly.
4. **Write the rollback procedure with exact commands.** Redeploy the previous successful build;
   name how to find it. For the database, state the policy: forward fix or restore from backup.
   Record the last measured rollback time.
5. **Write the backup schedule.** What is backed up, how often, where, encrypted with what, how
   long it is kept, and who can restore it. A backup nobody has restored is a hope.
6. **Run one restore into a scratch database.** Use the real backup. Verify row counts and one
   known query. Record the command, the duration and the result. Delete the scratch database.
7. **Define three to five alerts, by symptom.** Site down, error rate high, database unreachable
   or full, backup failed, certificate expiring. Each needs a threshold, a channel, a named
   person and the first action. No alert on a cause nobody can act on.
8. **Fire one alert for real.** Stop the app or use the provider's test button. Confirm it
   arrived, who saw it, and what they did. Record the time to notice.
9. **Write the incident flow**: detect → declare → mitigate → communicate → resolve → prevent.
   Mitigate before diagnosing; users care that it works, not why.
10. **Write the ownership table**: domain, host, database, email, backups, alerts, legal pages.
    Each row has a name, not a team.
11. **Do the findability test.** Ask the founder, or a stranger reading only the runbook, to find
    the rollback command and the alert
    channel without help. Note what confused them and fix the page.
12. **Update `STATE.md`, `PROGRESS.md`, and the runbook's "last tested" dates.**

## Output shape

`docs/9-ops/runbook.md`:

````markdown
# Runbook

Last tested: <date>. Owner: <name>. Emergency contact: <how>.

## Site is down — start here

1. Open <status page / dashboard URL>. Is the app or the database down?
2. Check the last deploy: <where>. If it was in the last 30 minutes, roll back:
   `<exact command>`.
3. If the database is down, check <provider status URL>; do not restart it blindly.
4. If nothing works, restore the last backup: see "Restore" below. Ask <name> first.
5. Write what happened in the incident log at the bottom.

## Environments

| | Local | Preview | Production |
|---|---|---|---|
| URL | `http://localhost:<port>` | <pattern> | <URL> |
| Database | local <engine> | <name> | <name> |
| Secret store | `.env` | host preview vars | host production vars |
| Deploy trigger | none | push branch | merge to `main` |

Variables that differ: <list>. Full list: `.env.example`.

## Deploy

- Who: <name>. From: `main`. Command: `<command>`.
- Verify: `/api/health` returns 200; open <page>; check version <where>.
- If the check fails: roll back, do not debug on production.

## Migrate

- Before: backup `<command>`; confirm it exists.
- Run: `<command>`; one migration at a time.
- After: `<read query>` returns the expected shape.
- Fails halfway: stop writes, <restore or forward-fix procedure>, notify <name>.

## Rollback

- App: `<exact command or dashboard steps>`.
- Database: <forward fix or restore; never edit an applied migration>.
- Last measured: <date>, <duration>. Target: under 5 minutes.

## Backup and restore

- Schedule: <frequency>. Retention: <days>. Location: <where>. Encrypted: <how>.
- Restore drill: <date>, <duration>, verified <row counts + query>.
- Restore command: `<command>`. Approval: <name>.

## Alerts

| Symptom | Threshold | Lands where | Who | First action |
|---|---|---|---|---|
| Site down | 2 failed checks, 1 min | <channel> | <name> | open dashboard; rollback if recent deploy |
| Error rate | >5% for 5 min | <channel> | <name> | check logs; rollback if new |
| Database unreachable | 1 min | <channel> | <name> | provider status; no blind restart |
| Backup failed | any failure | <channel> | <name> | rerun; check storage |
| Certificate | 14 days left | <channel> | <name> | renew; verify |

Last fired in a test: <date>, noticed in <time>.

## Ownership

| Piece | Owner | Backup person |
|---|---|---|
| Domain | <name> | <name> |
| Host | <name> | <name> |
| Database | <name> | <name> |
| Alerts | <name> | <name> |

## Incident log

| Date | What happened | Time to notice | Time to fix | Prevention action | Owner | Due |
|---|---|---|---|---|---|---|

## Assumptions

- <default taken, and what would change it>
````

## Exit criteria

- [ ] Rollback was performed for real, with the exact command and a measured time under five
      minutes.
- [ ] A real backup was restored into a scratch database, and row counts plus one query were
      verified.
- [ ] Backup schedule, retention, encryption and restore owner are written down.
- [ ] Every environment variable is documented; no value is in the runbook.
- [ ] Three to five alerts exist, each by symptom, with a channel, a named person and a first
      action.
- [ ] One alert was fired in a test, and the time to notice is recorded.
- [ ] The incident flow and ownership table are complete.
- [ ] A stranger — the founder, or the agent reading only the runbook — completed the rollback
      and restore; every gap found was fixed.
- [ ] The migration failure path is written, including the halfway case.
- [ ] `STATE.md` and `PROGRESS.md` are updated with the test dates.

## Hand off

- Step 10 uses the alert channel and the error log; it does not invent a second one.
- Step 11 uses the runbook during launch and the first two weeks.
- Every incident adds one prevention action with an owner and a date; the monthly review checks
  whether it happened.
- A host or database change reopens this step; the runbook is updated before the change, not
  after the first failure.

## Common failures

| Smell | What it means | Fix |
|---|---|---|
| "Rollback is in the dashboard somewhere" | not a procedure | write the exact steps and test them |
| Backup exists, restore never tested | the backup may be unreadable | restore into a scratch database now |
| Alerts on CPU and memory only | causes, not symptoms the founder can act on | alert on site down, errors, failed backup |
| Alert goes to a channel nobody reads | it is a log, not an alert | name a person and test delivery |
| Environment variables in someone's memory | the next deploy fails at 2am | list every name in the runbook |
| Incident log is empty | incidents are being forgotten | one row per incident, one prevention action |
| Runbook is eleven pages | nobody finds the command | one page, link the detail |
| Restore without approval | an accident becomes data loss | name who approves, in the runbook |
| Migration rerun blindly after a half failure | duplicate or corrupt data | stop, assess, restore or roll forward |
| One person owns everything | the bus factor is one | name a backup person per row |
