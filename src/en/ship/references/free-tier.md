# Free tier

No platform is the default. Pick one that carries v1 for free, and write the choice plus the
rejected alternative into an ADR (R23).

**Every number below was checked on the date shown, and is still only an input.** Terms change,
free tiers shrink, and a wrong assumption here is the most common way a hobby project turns into
an unexpected bill.

## Verified on 2026-12-11

Checked against each vendor's own docs on that date. These are inputs, not decisions: re-check
before signing up, and record the date in the ADR.

| Service | Free allowance | The catch that decides it | Source |
|---|---|---|---|
| Neon (Postgres) | 1 GB storage per project, 20 GB account total, 100 CU-hours per project per month, 5 GB egress, no card | compute scales to zero after 5 min idle; going over the allowance suspends compute until next month; no overage billing | neon.com/docs/introduction/plans |
| Supabase (Postgres + auth + storage) | 500 MB database, 1 GB file storage, 2 active projects, 50k MAU auth | free projects pause after ~7 days of inactivity; no backups on free | supabase.com/pricing |
| Turso (SQLite) | 5 GB, 100 databases, 500M rows read and 10M written per month | rows, not requests, are metered — the 10M writes go first; acquired by Supabase in Oct 2026, so check the plan before committing | turso.tech/pricing |
| Cloudflare D1 (SQLite) | 5 GB account total, 500 MB per database on free | Workers-only runtime; 500 MB per database is the real limit | developers.cloudflare.com/d1 |
| Render Postgres | 256 MB, free for 30 days | then deleted after a grace period — **not a free tier**, a trial | render.com/pricing |

**A trial is not a free tier.** Thirty days then deletion is the worst outcome for a founder: it
looks free during the build and fails after launch. Reject any plan with a deletion date.

## Platform → database → config

This table is the single source for the platform mapping. Step 0 fixes the intent, step 4 fixes
the engine, step 6 fixes the host and reads the right row here. Limit numbers still come from the
dated table above; never copy them into the project file.

| Environment | Database | Config file | Required | Trap |
|---|---|---|---|---|
| Local, personal | SQLite (one person, offline) or Postgres in Docker | `docker-compose.yml` + a double-click file | rebuild from zero with one command; named volume | no backup, no public URL |
| Render | Managed Postgres elsewhere or a paid plan; **no** SQLite file | `render.yaml` | `startCommand` uses `$PORT`, `healthCheckPath: /api/health`, `DATABASE_URL` from a secret | the free Postgres is a 30-day trial then deleted; ephemeral disk; free services sleep |
| Vercel | Serverless Postgres (Neon/Supabase) through a pooler | `vercel.json` | split Preview/Production env; pooled connection; functions cannot run long | no durable disk; a direct connection exhausts the pool; SQLite does not exist |
| Cloudflare | D1 (SQLite) or Hyperdrive → Postgres | `wrangler.toml` | a binding instead of a connection string; pinned `compatibility_date` | D1 is SQLite with per-database limits; not a full Node runtime |

**Minimum recipe.**

- **Local:** `docker compose up -d`, `./reset.sh`, open through the double-click file. No preview;
  rollback is `git revert`.
- **Render:** `render.yaml` declares `runtime`, `buildCommand`, `startCommand` using `$PORT`,
  `healthCheckPath`; the database is created at an external provider and `DATABASE_URL` is pasted
  into a secret. Never place a SQLite file on the service disk.
- **Vercel:** connect the repo, set `POSTGRES_URL` (pooled) separately for Preview and Production,
  keep build/output in `vercel.json`; no route runs longer than a function allows.
- **Cloudflare:** `wrangler.toml` declares a `DB` binding (D1) or `HYPERDRIVE`; `wrangler deploy`;
  D1 migrations run with `wrangler d1 migrations apply`.

**Check before committing.** If the host cannot keep the step-4 engine, has no pooler for
serverless, or its free database has a deletion date — change host or plan, not the schema, and
never put a SQLite file on ephemeral disk.

## Choosing the database

Choose the **engine** at step 4 from the data; choose the **host** at step 6 from the engine.
Do not start from a vendor list — that is how a schema ends up shaped by a free plan.

1. **Postgres unless the brief says otherwise.** Relational data (orders and lines, bookings,
   memberships) needs joins, constraints and transactions. Postgres gives all three and one
   obvious path to every host.
2. **SQLite only for one device, offline, embedded, or genuinely single-user.** It removes a
   server, but the query model, types and concurrency differ; "SQLite now, Postgres later" is a
   migration project. Say that cost out loud before choosing it.
3. **Anything else needs an ADR.** A document store or another relational engine only when an
   existing system demands it, and the ADR names what would force a change.
4. **Same engine locally and hosted.** Step 4 runs it on the laptop (container or native); step 6
   provisions the same engine and runs the same migrations. No account, no limit, no cost while
   the schema is still moving.
5. **Check the free tier at step 6, not here.** The numbers below are dated; re-check them then.
   Pay only on a measured limit: name the number that was hit, the date, and the monthly cost.
   That is an ADR, not a click.

## Candidate matrix

| Platform | What it is good at | Typical free tier | Known catch to verify |
|---|---|---|---|
| Vercel | Next.js, previews per branch, fastest to a URL | Hobby plan | Hobby terms restrict commercial use; a real business may need a paid plan |
| Cloudflare | Cheapest at scale, edge, static + Workers + D1 + R2 | Workers/Pages daily request allowance | Narrower runtime than Node; D1 is SQLite with limits |
| Render | Real long-running server, cron, background workers, Postgres | Free web service | Free service sleeps after inactivity; cold start is slow |
| Fly.io / Railway | Containers, global | Trial credits only, usually | Not free long term; card often required |
| Neon | Serverless Postgres | Small storage, autosuspend | First query after idle is slow; connection limits |
| Supabase | Postgres + auth + storage + realtime in one | Generous starter | Project pauses after inactivity |
| Turso | SQLite at the edge | Small storage | Different query model from Postgres; migration cost later |

## By feature

A capability shortlist, not a brand decision. Pick one per need, verify the terms on the day,
and record it in the ADR (R17, R23). The cheapest option that the founder can still operate
alone wins.

| Need | Start with | The catch that decides it |
|---|---|---|
| Login and accounts | the host's auth, or one hosted identity service | migrating users later is painful; store the provider subject, never a password |
| Transactional email | one hosted email API with a free daily cap | shared-IP deliverability; verify the sender domain before launch |
| Files and images | object storage plus a CDN | egress and image transforms are the bill; compress on upload |
| Payments | a hosted checkout | fees and payout country matter more than the SDK; never store card data |
| Search | the database's full-text search first | a separate engine adds sync and cost; move only when a query is measured slow |
| Realtime | the host's built-in channel, or polling | websockets need a long-running runtime; polling is enough for most v1 |
| Background jobs | the host's cron or queue | serverless timeouts; a job that must finish needs a real worker |
| AI features | one hosted model API behind a server route | per-token cost and latency; cache, cap, and never put a key in the client |
| Analytics | privacy-light page analytics first | cookie banners and residency; measure the one metric from step 1 |

## How to choose

1. Read the brief: does anything need a long-running process, a scheduled job, a websocket,
   a background worker, more than one region?
   - No → a serverless platform plus a serverless database is enough.
   - Yes → a platform with a real server (Render-class), not a serverless one.
2. Check the free tier against the *success metric*, not today's traffic. If the metric
   means 500 bookings a day, size for that.
3. Check the commercial-use terms. For a business, a free plan that forbids commercial use is
   not free — it is a future bill and a migration.
4. Prefer the platform the founder can operate alone after handover.
5. Record: chosen, rejected, reason, and the date the terms were checked.
6. **Check the exit.** Export the core records (CSV or a SQL dump) before committing. A free
   tier that traps the data is a future migration, not a saving.

## Output

`docs/adr/ADR-00x-host.md`:

```markdown
# ADR-00x: Host

Status: accepted on YYYY-MM-DD
Context: <constraints from the brief: budget, jobs, region>
Decision: <host> + <database service, same engine as step 4>
Alternatives rejected: <host> because <reason>
Free tier checked: <url>, <date> — <the actual limits found>
Triggers to revisit: <what would force a move, and rough cost of moving>
```
