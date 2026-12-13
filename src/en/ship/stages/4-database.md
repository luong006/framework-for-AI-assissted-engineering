---
name: Ship 4 — Database
description: Step 4 of the pipeline. Choose the database engine first, then turn the step 3 ERD into a real schema with migrations and seed data that run on an empty database. Load when STATE.md is at step 4, or when a slice needs a schema change.
---

# Step 4 — Database

Step 3 drew the data. This step makes it real: pick the engine, write the first migration, add
sample data, and prove the whole thing rebuilds from zero with one command. The schema is still
cheap to change; that is the point of doing it before any screen exists.

**No-data path.** If step 3 recorded that nothing is stored, skip this step, write the reason in
`STATE.md`, and go to step 5. Step 6 still proves the app runs and deploys.

## Load when

- `docs/STATE.md` has `step: 4`.
- A slice from step 7 needs a column, table or constraint. Change the ERD at step 3 in the same
  work, then add a migration here. Never edit an applied migration.

## Inputs

- `docs/3-erd/erd.md` — tables, keys, delete rules, ownership columns, and the line `ERD
  approved: <name>, <date>`. This is the source of the first migration; the database does not get
  to invent a shape.
- `docs/2-behavior/prd.md` — the `B#` list, to check that the seed can act out every behavior.
- `docs/1-idea/brief.md` — the metric and scale, to size the choice without guessing.
- `references/craft.md` — the data-layer rules: what the database must enforce, indexes, soft
  delete and identity. Read the data section before writing the first migration.
- `references/free-tier.md` — dated limits. Re-read it; do not choose from memory.

No hosted account is opened here. The local database is enough until step 6.

## The engine comes first

The engine is a property of the data and the product, not of the host. Choose it once, use the
same engine locally and hosted. A SQLite-now/Postgres-later plan is a migration project wearing
a shortcut's clothes.

| Engine | Use when | Cost of being wrong |
|---|---|---|
| **PostgreSQL** (default) | relational data: orders and lines, bookings, membership, anything with joins and money | none; every host offers it |
| **SQLite** | one user or one device, embedded, offline, read-mostly, or a genuinely small single-region tool | moving to a server later rewrites queries, types and concurrency |
| **The browser's own store** (IndexedDB) | the product is static files: no server process, one device, one person, and the data never leaves the browser | no shared data, no cross-device sync; "clear browsing data" is a delete button |
| Another relational engine | the founder already runs it and can operate it | fewer free hosts, a smaller hiring pool |
| A document store | the data is genuinely a tree per record and never joined | reporting and money get hard; needs an ADR |

**Browser-only is a different shape, not a smaller Postgres.** When step 0 chose the browser-only
profile, the engine is the browser's store — IndexedDB directly, or a small wrapper such as Dexie.
There is no migration file, no Docker image and no connection string. The guarantees do not
disappear; they move:

| Server shape | Browser shape |
|---|---|
| `0001_init.sql` | the store and index definition, created on first open |
| numbered migrations | one forward-only version number in one module, each step with an upgrade function |
| `seed.sql` | a JSON fixture parsed by the same loader the product uses |
| `reset.sh` | a reset command that refuses to run outside `localhost` |
| `schema.sql` dump | the store and index table in `db/README.md`, written by hand because nothing generates it |
| backup and restore | say plainly whether there is one; without an export, "clear site data" deletes the product's memory |

The rest of the step still holds: one engine everywhere (there is no hosted side), deterministic
seed data, no speculative index, and real output pasted as proof. Do not propose `docker compose`
for a product with no server.

Default to Postgres unless the brief says "one device" or "offline". Record the choice in
`db/README.md`. Write `docs/adr/ADR-00x-database.md` only when the choice is not Postgres; the
ADR names the reason, the rejected option, and what would force a change.

**Version is part of the choice.** Pin it (`postgres:17`, not `postgres:latest`) and write the
version in `db/README.md`, so the laptop, CI and the host run the same thing.

**The engine decides the host, not the other way round.** The platform → engine → config table
lives in `references/free-tier.md`, under "Platform → database → config". Two bans, checked here
rather than at step 6:

- **A SQLite file never goes on a host with ephemeral disk** (Render, Vercel, Workers): every
  restart loses it. SQLite lives on the machine, in a container with a named volume, or in
  Cloudflare D1.
- **Serverless never opens Postgres directly.** Vercel and Workers start many instances; go
  through a pooler (Neon/Supabase pooler, Hyperdrive) with a small pool. If the chosen host has no
  pooler, that is a reason to change the host at step 6, never a reason to change the schema.

## Ask before you build

One round per turn, at most five questions, each with a default. Ask only what changes the
engine, the migration or the seed; a second round only if the first left one of those open.

In idea-first mode, choose the defaults, draft the artifact, and ask only the two questions that
need the founder; the rounds below are the answers-first script.

### Round 1 — engine and access

| # | Question | Default | What it changes |
|---|---|---|---|
| 1 | Will more than one person write at the same moment? | yes, even a handful | rules out SQLite |
| 2 | Does the product need to work offline or on one device? | no | SQLite becomes a real candidate |
| 3 | Does any data have to stay in one country, or follow a compliance rule? | no | the host, and later the region |
| 4 | Does the founder already run a database they can operate? | no | reuse it, or do not |
| 5 | How big is a year of data, in rows? | thousands, not millions | whether to worry about size now (usually not) |

### Round 2 — change and recovery

| # | Question | Default | What it changes |
|---|---|---|---|
| 1 | What will change most in the first month, columns or whole tables? | columns on existing tables | expand/contract discipline, seed shape |
| 2 | If the database is lost tonight, what is acceptable? | lose at most a day | backup and restore written now, not at launch |
| 3 | One currency and one time zone? | yes, money in minor units, time in UTC | column types and constraints |
| 4 | Who may hard-delete a row? | only the founder, by hand; the app soft-deletes | delete grants and the ERD's delete rule |
| 5 | Does the demo need realistic names and history? | yes, 5–10 rows per table | seed volume and determinism |

Hard limit: two rounds. Anything unknown goes under `## Assumptions` in `db/README.md` with the
default chosen. Do not ask about hosting providers here; step 6 owns that decision.

## Procedure

1. **Check the approval gate.** Run
   `scripts/check-erd.sh --require-approval docs/3-erd/erd.md`, then read
   `ERD approved: <name>, <date>` in `erd.md` and `erd_approved` in `STATE.md`. If any of the
   three is missing, stop: write `blocked_on_human` and go back to step 3. There is no exception
   for "the picture is clear".
2. **Read the ERD, do not redraw it.** Every table, key, delete rule and owner column in the
   migration must exist in the ERD. A shape the ERD does not have goes back to step 3 first.
3. **Choose the engine** with the table above. Write the reason, the version and the rejected
   option in `db/README.md`. Non-default → ADR.
4. **Make the local engine start with one command.** Preferred: `db/docker-compose.yml` with a
   pinned image and a named volume, started by `docker compose up -d`. If the founder cannot run
   containers, install the engine natively and write those steps instead. One path, written down.
5. **Pick one migration method.** Either numbered plain-SQL files (`0001_init.sql`,
   `0002_…`) or the ORM's migration tool. Rules either way: checked into git, applied in order,
   deterministic, never edited after it has run anywhere, and forward-only.
6. **Write `0001_init.sql` from the ERD.** Exact names. Primary keys, foreign keys with the
   ERD's delete action, `NOT NULL` where the behavior requires a value, `UNIQUE` where the ERD
   marked `UK`, `CHECK` for money and counts. No table, no column "for later".
7. **Map the generic ERD types once.** Postgres: `uuid`, `text`, `integer`, `bigint`,
   `timestamptz`, `boolean`, money as `integer` minor units. SQLite: `TEXT`, `INTEGER`, `REAL`,
   timestamps as ISO-8601 UTC text, ids as text. Write the mapping in `db/README.md`; never
   mix two spellings of the same type.
8. **Add only indexes a known query needs.** A foreign key used in a join, a unique lookup. No
   speculative index; measure before adding one.
9. **Run the migration on an empty database.** Fix it until it runs clean, from zero, with no
   manual step. A migration that only works on your machine is not done.
10. **Write the seed.** `db/seed/seed.sql`: fixed ids or natural keys, no random values, no real
    personal data, no secrets. At least one row path for every `B#`, so the first slice has
    something to show. Re-running reset must give the same database.
11. **Write `db/reset.sh`.** Drop, create, migrate, seed — development only. It must refuse to
    run when the connection string is not local; a reset pointed at production is a data loss
    incident, not a mistake.
12. **Prove it with real output.** Destroy the volume, run reset, then run two reads: a count per
    table and the join that serves the first behavior. Paste the commands and their output into
    `db/README.md`.
13. **Generate `db/schema.sql`** as a dump of the migrated database, for review and diffing. It
    is generated, never hand-edited; `migrations/` stays the source of truth.

## Changing a schema that is already live

R4, expand/contract. One migration does one safe step:

1. **Expand**: add the new column as nullable (or with a safe default), or add the new table.
   Nothing that reads the old shape breaks.
2. **Backfill**: fill existing rows in a separate, re-runnable statement.
3. **Switch**: the new code writes and reads both old and new, then only the new.
4. **Contract**: a later migration drops the old column, after no code reads it.

Never rename or drop a column in the same migration that adds its replacement. Never edit a
migration that has already run on the hosted database; add the next number instead. The way back
is a backup plus a forward fix, not a rewritten history.

## After the first deploy

From the first production deploy at step 6, the database is no longer a draft. On production, and
on any staging that holds real data, **these are forbidden**:

- `reset.sh`, `dropdb`, `DROP TABLE`, `DROP SCHEMA`, `DROP DATABASE`, `TRUNCATE`;
- deleting a volume or a database file, `prisma migrate reset --force`, `--force-reset`, or any
  "drop and start over" flag;
- running the seed over real rows, editing a migration that has run, or changing the schema by
  hand in the dashboard.

Every change goes through an **incremental migration** plus expand/contract below. Before a
migration on an environment with data: take a backup or snapshot, run it on preview/staging
first, and write the way back. `db/reset.sh` is local-only and already refuses a non-local
connection.

If someone asks for a production reset to "fix it fast": stop, say what would be lost, ask for a
separate approval, and prefer restoring from backup. A production reset is a data incident, not a
debug step. This rule is R36.

## Seed rules

- **Deterministic.** Same reset, same rows, same ids. A demo that changes every run cannot be
  debugged and cannot be a test fixture.
- **Covers every behavior.** For each `B#`, enough rows to act out its main path and its refusal
  path.
- **Realistic and fake.** Names and prices that look real, belonging to nobody. Never a real
  customer, never a real email.
- **Small.** Five to ten rows per table is a demo; ten thousand is a load test and belongs
  somewhere else.
- **Idempotent by reset.** `seed.sql` runs after a fresh migrate, not on top of live data.

## Output shape

```
db/
  README.md              engine, version, commands, type map, restore, proof output
  docker-compose.yml     the local engine, pinned (or a native-install section in README)
  migrations/
    0001_init.sql        built from the ERD, runs on an empty database
  seed/
    seed.sql             deterministic, covers every B#
  reset.sh               drop → migrate → seed, local only
  schema.sql             generated dump, read-only
```

`db/README.md` holds, in this order:

```markdown
# Database

Engine: PostgreSQL 17. Chosen because <one sentence>. Rejected: <option> because <reason>.
Same engine locally and hosted. Host chosen at step 6.

## Commands

- start: `docker compose up -d`
- migrate: `<command>`
- seed: `<command>`
- reset (local only): `./reset.sh`
- read back: `<command>`

## Type map

| ERD | Postgres | Notes |
|---|---|---|
| `uuid` | `uuid` | `gen_random_uuid()` |
| `timestamptz` | `timestamptz` | stored UTC |
| money | `integer` | minor units, e.g. cents |

## Restore

<how a backup is taken and restored, and who does it>

## Proof

<the reset command and its real output, plus two read queries>

## Assumptions

- <decision taken with the default, and what would change it>
```

For the browser-only profile, read the exit criteria below against the equivalents table: the
guarantee is the same, the file names are not.

## Exit criteria

- [ ] The step-3 gate is approved: `ERD approved` in `erd.md` and `erd_approved` in `STATE.md`.
- [ ] Engine chosen, version pinned, and the reason written in `db/README.md`.
- [ ] The same engine is used locally and planned for the host; no SQLite-now/Postgres-later.
- [ ] A non-default engine has an ADR naming the reason and the rejected option.
- [ ] `0001_init.sql` runs clean on an empty database with one command.
- [ ] Every ERD table and column exists, with the same names; no extra speculative objects.
- [ ] Foreign keys, `NOT NULL`, `UNIQUE`, `CHECK` and delete actions match the ERD.
- [ ] Money is integer minor units; time is UTC; no float for money.
- [ ] The seed is deterministic, covers every `B#`, and contains no real personal data.
- [ ] `reset.sh` refuses a non-local connection string, and no destructive command can point at
      production.
- [ ] The migration path for an environment with data has a backup, a preview run, and a way back.
- [ ] Reset, migrate, seed and two reads were run and their real output is in `db/README.md`.
- [ ] Backup and restore are written down, with who performs them.
- [ ] `db/schema.sql` is generated and `migrations/` is the only source of truth.
- [ ] No secret is in git; `.env.example` names the variable and nothing else.

## Hand off

- Next: step 5. It reads the owner columns (`owner_id`, `tenant_id`, `customer_id`) and writes
  who may see which row; the database must not be public.
- Step 6 provisions the hosted database **with the same engine and the same migrations**. If the
  chosen host only offers a different engine, return to this step and the ADR; do not silently
  switch and do not maintain two schemas.
- Step 7 opens slices against this schema. A new column starts at step 2/3, then a numbered
  migration here, then the slice. Expand/contract applies from the first hosted deploy.
- The seed is reused by demos and end-to-end tests; changing it changes both, on purpose.

## Common failures

| Smell | What it means | Fix |
|---|---|---|
| "SQLite now, Postgres later" | a migration project hidden in a shortcut | choose the final engine now; local Postgres is free |
| `postgres:latest` | the laptop and the host drift apart | pin the version |
| A table in the migration that is not in the ERD | the schema invented a shape | go back to step 3, update the picture |
| Editing `0001_init.sql` after it ran | two databases, two histories | add `0002_…` |
| Rename and replace in one migration | the running app breaks mid-deploy | expand, backfill, switch, contract |
| `float` or `numeric` for money | rounding errors in an invoice | integer minor units |
| Local time without a zone | the same row means two instants | UTC, `timestamptz` |
| Seed uses `random()` or real emails | demos differ and tests flake | fixed ids, fake data |
| Seed only happy rows | refusal paths have nothing to test | add one row per edge the behavior names |
| `reset.sh` with no guard | one typo deletes production | refuse any non-local connection |
| Index on every column | writes slow down for no measured reason | index the known queries only |
| Backup "we will add it later" | the first incident is the first backup | write the restore path now |
| A SQLite file on Render/Vercel | ephemeral disk, restart loses data | hosted Postgres or D1; see the platform table |
| `--force-reset` on a hosted database | wipes real rows in one command | incremental migrations; reset is local only (R36) |
| Editing the schema by hand in the dashboard | nobody can reproduce it, migrations drift | change the migration, run it on preview |
| `docker compose` and `0001_init.sql` for an app with no server | the engine table stopped at SQLite, so the shape was copied from a server product | use the browser store and the equivalents above |
