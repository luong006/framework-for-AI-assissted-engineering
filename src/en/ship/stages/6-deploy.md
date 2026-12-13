---
name: Ship 6 — Walking skeleton
description: Step 6 of the pipeline. Put an empty but real product on the internet: repo, CI, health check, hosted database, one page reading one row, a live URL and a tested rollback. Load when STATE.md is at step 6.
---

# Step 6 — Walking skeleton, live

A **walking skeleton** is the thinnest path that runs through the real system: build, server,
database, page, deploy. It has no product features. It is not a prototype and it is not thrown
away. Its job is to prove the pipeline works before the first feature depends on it.

The founder can click a URL at the end of this step. That URL is the product's future home.

**Local profile.** If step 0 chose local, there is no URL and no hosted database. The skeleton
is the same path, run on this machine: the app starts the way the founder will start it, the
local database is migrated and seeded, one page reads a row, and `git revert` is the rollback.
For a non-technical owner, "starts" means a double-click file (`.cmd`, `.command`, or a desktop
shortcut) with the command inside; a command to paste is not a handover. On the browser-only
profile, skip the migrate and seed steps — the store and its fixture are created on first open —
and prove the store survives a reload. In the procedure
below, use a local repository in step 1, skip 2, 3, 8 and 9, use the local database in 5–7, run
the same build and test commands locally, use `git revert` as the rollback in step 11, and the
start command written in step 4. The exit criteria below apply to the hosted profile.

## Load when

- `docs/STATE.md` has `step: 6`.
- The host, region, runtime shape or database engine changes later. Re-run the affected parts;
  do not patch a live system by hand and call it a migration.

## Inputs

- `docs/1-idea/brief.md` — the audience, the metric, and the free-tier ceiling.
- `docs/2-behavior/prd.md` — `B1…B5`; the slice plan is built from these, not from screens.
- `db/README.md` — engine, version, migration and seed commands. The hosted database, when
  there is one, must use the same engine.
- `docs/5-safety/architecture.md` — the environment variables, the public paths, the connection
  rule.
- `references/free-tier.md` — dated platform limits. Re-check the terms today; do not choose
  from memory.

## What belongs in the skeleton

| In | Out |
|---|---|
| A repository the founder owns | Product features |
| Build and test on every push | Login, forms, uploads |
| A `/api/health` endpoint that checks the database | Styling and brand polish |
| The real schema, migrated on the host | A custom domain, unless already owned |
| One page that reads one real row | Analytics, payments, email |
| Every environment variable written down | A second environment |
| A preview per branch and production on main | A microservice split |
| One rollback, actually performed | Performance tuning |

If it is not needed to prove the path, it waits.

## Choose the host here

Choose from `references/free-tier.md` with the brief in hand. No default brand (R23). Work in
this order, because a later choice cannot repair an earlier one:

1. **Runtime shape.** Does anything need a long-running server, a scheduled job, a websocket or
   a background worker? If yes, a serverless-only host is wrong, whatever its free tier says.
2. **Database engine.** The host must support the engine chosen at step 4. If it cannot, stop:
   go back to step 4 and the ADR, not sideways into a second schema.
3. **Free tier against the success metric**, not today's traffic. If the metric means 500
   bookings a day, size for that.
4. **Commercial terms.** A free plan that forbids commercial use is not free for a business; it
   is a future bill and a migration.
5. **Founder operability.** Prefer the host the founder can still open, read and redeploy alone
   after handover.
6. **Region and compliance**, only when the brief names one.

Record the chosen host, the rejected option, the reason, the date the terms were checked, and
the limit that would force a change, in `docs/adr/ADR-00x-host.md`.

## Platform config

The full table (database, config file, environment variables, trap) lives in
`references/free-tier.md`, under "Platform → database → config". This step needs four rows:

| Host | Config file | Required | Trap |
|---|---|---|---|
| Render | `render.yaml` | `startCommand` uses `$PORT`, `healthCheckPath: /api/health`, external database or a paid plan | the free Postgres is a 30-day trial, not a free tier; free services sleep |
| Vercel | `vercel.json` | serverless Postgres through a pooler, Preview/Production env split | no durable disk, no long-running server, no SQLite |
| Cloudflare | `wrangler.toml` | D1 or Hyperdrive binding, `compatibility_date` | D1 is SQLite with per-database limits; not a full Node runtime |
| Local | `docker-compose.yml` or a double-click file | rebuild from zero with one command | no preview, no public URL |

Never copy limit numbers from memory into the project file: open `free-tier.md`, check the date,
write the date.

## Ask before you build

One round per turn, at most five questions, each with a default. Ask only what changes the host
or the skeleton; a second round only if the first left one of those open.

In idea-first mode, choose the defaults, draft the artifact, and ask only the two questions that
need the founder; the rounds below are the answers-first script.

### Round 1 — shape and host

| # | Question | Default | What it changes |
|---|---|---|---|
| 1 | Does anything need a long-running process, cron, websocket or background worker? | no | serverless host vs a real server |
| 2 | At the success metric, how many requests or users per day? | tens, not thousands | whether the free tier fits |
| 3 | Is this a business, or a personal experiment? | a business | commercial-use terms become blocking |
| 4 | Must data stay in one country or region? | no | the host and the database region |
| 5 | Will the founder deploy from a dashboard, or is a CLI acceptable? | dashboard plus agent-run CLI | which host is operable |

### Round 2 — repo and proof

| # | Question | Default | What it changes |
|---|---|---|---|
| 1 | Who owns the Git remote, and what is the repository called? | the founder, `<project-slug>` | access and deploy permissions |
| 2 | Is `main` the production branch? | yes | CI and deploy triggers |
| 3 | Is the hosted database the same engine as local? | yes, required | stop and return to step 4 if no |
| 4 | Is the platform's free subdomain acceptable for now? | yes, custom domain later | DNS work and TLS |
| 5 | Do you need a preview URL for every branch? | yes | CI configuration and review habit |

Hard limit: two rounds. Unknown answers go under `## Assumptions` in
`docs/6-deploy/plan.md` with the safe default. Never choose a host whose limits you have not
read today.

## Procedure

1. **Open the accounts, then create the remote repository.** This is the first step that needs
   one. From the step-0 checklist, the founder signs up, verifies the email, turns on 2FA and
   creates an empty repository in one sitting; the agent does not sign up and never receives a
   password. Push the scaffold. The founder owns it; the agent gets a scoped token only if it
   must push. Add the row to `access.md` with the checked-on date.
2. **Pick the host** with the order above. Write the ADR before creating anything.
3. **Create the hosted database** with the same engine and version as `db/README.md`. Private
   connection, TLS required, app user without schema rights. On Vercel/Workers use the pooled
   connection string, not a direct one. Run the step-4 migrations; do not hand-edit the hosted
   schema. From here this database is real data: no reset, no drop (R36).
4. **Write the commands down** in `AGENTS.md`: install, build, test, start, migrate. The agent,
   CI and the founder all use the same commands.
5. **Add `/api/health`.** It returns **200** only when the app can answer and the database
   responds to a trivial read (`SELECT 1`). When the database cannot connect it returns **503**,
   not 200 and not 500: 503 says "a dependency is down", 500 says "the code is broken", and
   monitoring must tell them apart. On failure write one structured log line (`level=error`,
   `check=db`, `code`, `request_id`); never log the connection string, a password or a stack
   trace to the response. The route never exposes a version or a hostname.
6. **Add one page that reads one real row** from the hosted database. A count or a seeded record
   is enough. It proves the whole path: browser → server → database → browser.
7. **List every environment variable** in `docs/6-deploy/plan.md`, with which environments have
   it and which are secret. `.env.example` holds names only. A public-prefixed variable never
   holds a secret.
8. **Add CI**: install, build, test on every push and pull request. Production deploys only
   from `main` after the checks pass. A preview is created per branch when the host supports it,
   and a preview uses its own database or schema — never the production database.
9. **Deploy production.** Open the URL as a stranger would: `/api/health` returns 200, the row is
   visible, no console error, no mixed-content warning.
10. **Run the smoke test after every deploy.** Three steps, in order: `curl -i <url>/api/health`
    must return 200; write one real row through the app and read it back (and delete it if it is
    test data); open the host's log and confirm no new errors. Paste the real output into the
    "Skeleton evidence" table. A failing smoke test means the deploy is not done, even when CI is
    green.
11. **Exercise rollback once.** Push a harmless visible change (a version string), let it
    deploy, then redeploy the previous successful build. Record the exact command and the time
    it took. Do not test rollback for the first time during an incident.
12. **Raise the map to M2.** Add one `Services` row per thing that runs the product — app, host,
    database, mail — with its layer, real cost, source, checked date and failure plan. Run
    `scripts/check-map.sh`. A service with no price or no failure plan is not production.
13. **Write the slice plan**, riskiest behavior first. Three to five slices for v1, each one
    behavior with its `B#`, its preview check and its acceptance line. A slice that cannot be
    demonstrated alone is not a slice.
14. **Update `STATE.md` and `PROGRESS.md`.** Ask the founder to open the URL and approve it in
    their own words.

## Output shape

`docs/6-deploy/plan.md`:

````markdown
# Deploy plan

Covers: B1–B<last>, every behavior in `docs/2-behavior/prd.md`. Host chosen: <name>. Checked: <date>.

## Host decision

| | Choice | Reason |
|---|---|---|
| Chosen | <host> | <runtime, DB engine, free tier, operability> |
| Rejected | <host> | <the measured reason> |
| Would change if | <limit or trigger> | <where the numbers came from, date> |

ADR: `docs/adr/ADR-00x-host.md`.

## Approval

Production deploys from `main` for every slice in `docs/6-deploy/plan.md`: approved by <name> on <date>.
Anything outside those slices, a schema migration, or a new paid service: ask again.

## URLs

- Production: <https://…>
- Preview pattern: <https://…>
- Dashboard: <link>
- Repository: <link>

## Environment

| Variable | Local | Preview | Production | Secret |
|---|---|---|---|---|
| `DATABASE_URL` | yes | yes | yes | yes |
| `SESSION_SECRET` | yes | yes | yes | yes |

Full list: `.env.example`. Values live only in the host's secret store.

## Commands

- install: `<command>`
- build: `<command>`
- test: `<command>`
- start: `<command>`
- migrate: `<command>`

## Skeleton evidence

| Check | Command or action | Real result |
|---|---|---|
| CI green | <run link> | <output> |
| `/api/health` | `curl -i <url>/api/health` | `200`, database ok |
| One row writes then reads | <command or action> | <value written, value read back> |
| One row reads back on a page | <page URL> | <what was seen> |
| Log after deploy | <dashboard log> | no new errors |
| Preview per branch | <preview URL> | <output> |
| Rollback | <command> | <time>, previous build live |
| No secret in client | <search> | no match |

## Slice plan

| # | B# | Behavior | Risk | Preview check | Status |
|---|---|---|---|---|---|
| 1 | B1 | <one behavior> | highest | <what to click> | open |
| 2 | B2 | <one behavior> | | | open |

## Assumptions

- <default taken, and what would change it>
````

## Exit criteria

- [ ] The repository belongs to the founder; the agent has a scoped, revocable token.
- [ ] Host chosen from the dated matrix, with the rejected option and a check date in an ADR.
- [ ] The hosted database uses the same engine and version as step 4; migrations ran there.
- [ ] A push shows a build; CI is green; production deploys only from `main`.
- [ ] A preview URL exists for a branch and differs from production only in its variables.
- [ ] `/api/health` returns 200 with the database up, 503 with it down; failures are logged in
      structure and leak nothing.
- [ ] One deployed page reads one real row from the hosted database.
- [ ] The post-deploy smoke test ran: health 200, one real row written and read back, clean log;
      the real output is in `plan.md`.
- [ ] Preview has its own database/schema and never points at production.
- [ ] Every environment variable is documented; no secret is in git or in a public variable.
- [ ] Rollback was performed once, with the command and the measured time recorded.
- [ ] The slice plan holds three to five behaviors, riskiest first, each with a `B#`.
- [ ] The founder opened the production URL and approved it.
- [ ] `plan.md` records the standing approval for slice deploys, and what reopens it.

## Hand off

- Steps 7–8 take the top slice from `docs/6-deploy/plan.md`. One behavior per turn, end to end.
- Step 9 writes the runbook from the commands actually used here, and measures rollback again
  under five minutes.
- Step 10 instruments the metric and tests the alert on this live system.
- A host change later reopens this step and its ADR. It is never a quiet dashboard edit.

## Common failures

| Smell | What it means | Fix |
|---|---|---|
| Features before the skeleton | the pipeline is unproven and the first bug is ambiguous | ship the empty path first |
| Host chosen by popularity | limits and runtime were not compared | choose against the brief and the dated matrix |
| SQLite local, Postgres hosted | two engines, two behaviours | return to step 4; same engine |
| `/api/health` always returns 200 | it reports liveness, not readiness | check the database and return 503 on failure |
| Health is green but the page is blank | it proved a process, not the data path | smoke-test a real row write and read |
| Preview points at the production database | test rows mix with real rows, and one preview reset wipes them | a separate database or schema per preview |
| Health page prints the version and config | reconnaissance for an attacker | return status only |
| Deploying from a laptop | no repeatable path, no history | deploy from CI on `main` |
| Preview uses production data | test rows and real rows mix | separate database or schema per preview |
| Rollback "we will figure it out" | the first incident is the first test | exercise it now, record the time |
| Custom domain before the skeleton | DNS and TLS hide the real work | use the free subdomain until the path is green |
| Slice plan is a feature list | screens are not behaviors | rewrite each row as one `B#` |
| Every branch deploys to production | untested work reaches users | production from `main` only |
