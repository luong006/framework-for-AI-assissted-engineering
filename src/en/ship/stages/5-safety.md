---
name: Ship 5 — Safe baseline
description: Step 5 of the pipeline. Four cheap controls before the first screen or route: no secret in git, a private database, a written data-visibility matrix, and validation at every boundary. Load when STATE.md is at step 5, or before the first API route.
---

# Step 5 — Safe baseline

Four things are cheap now and expensive after real users arrive. None of them is advanced
security: they are the floor a product stands on. The goal is not "secure"; it is "no obvious
hole, and the rules are written down".

## Load when

- `docs/STATE.md` has `step: 5`.
- A slice is about to add its first API route, form, upload or login. Re-read the matrix before
  writing the handler.
- A new table or role appears: add its row to the matrix in the same change.

## Inputs

- `docs/3-erd/erd.md` — every table, its owner column, and its delete rule. A table with no
  owner column is public or a bug; decide which.
- `docs/2-behavior/prd.md` — who acts in each `B#`, including the refusal paths.
- `docs/1-idea/brief.md` — whether payment, health or identity data is in scope. If it is, stop
  and read the refuse conditions in `references/rules.md` first.
- `db/README.md` — how the database is reached, and which user the app uses.

## The four controls

1. **No secret in git.** Real values live in the host's secret store or the founder's password
   manager. The repository holds `.env.example` with names and empty values (R3).
2. **The database is not public.** A private connection string, server-side only. The browser
   never receives it, and the database port is not open to the internet.
3. **Who sees which row is decided before the first route.** A matrix, table by table, default
   deny. The server enforces it; the client only hides what it is told to hide.
4. **Every boundary validates.** Form and API. The client check is for speed; the server check
   is the only one that counts.

**When there is no server.** A browser-only or static product has no connection string to keep
private and no role to deny. Do not spend the step on four "not applicable" lines; replace each
control with the boundary that exists:

1. **No secret in git** becomes: no key, token or connection string in the bundle, including a
   committed `.env`. The check is `git grep -nE 'sk-|ghp_|postgres://[^[:space:]]*:[^[:space:]]*@'`.
2. **The database is not public** becomes: no code path returns a row to anyone but the page. The
   store belongs to the browser origin; nothing listens on a port.
3. **The visibility matrix** has one column, the device holder. Write a line saying why no owner
   column exists, so it does not read as an omission.
4. **Validation** covers the real boundaries: every file a person imports (type, size, count,
   parse), every text field, and anything rendered as HTML. Escape on render, cap the import.

The risk moves from access control to injected content and shared machines: a song title is user
input, and anyone using the same browser profile sees the data. Say both in one line instead of
writing a WAF paragraph.

Everything else — rate limits, one alert, a cost model — belongs to step 10. An audit log, a WAF
or a pen test is out of scope for v1; say so rather than pretend.

## Ask before you build

One round per turn, at most five questions, each with a default. Ask only what changes a row of
the matrix or a line of code; a second round only if the first left one of those open.

In idea-first mode, choose the defaults, draft the artifact, and ask only the two questions that
need the founder; the rounds below are the answers-first script.

### Round 1 — roles and rows

| # | Question | Default | What it changes |
|---|---|---|---|
| 1 | Who uses the product: visitor, signed-in user, staff, you? | visitor, user, owner-admin | the matrix columns |
| 2 | For a `<table>` row, who may read it? | its owner, plus you | `owner_id` filter and the read rule |
| 3 | Who may create, edit and delete it? | the owner edits; only you delete | write rules and soft delete |
| 4 | Is anything readable without signing in? | no, except the marketing page | public paths and their tests |
| 5 | Is any data payment, health, or government ID? | no | if yes, stop: step 5 cannot cover it alone |

### Round 2 — entry and failure

| # | Question | Default | What it changes |
|---|---|---|---|
| 1 | Which fields does a user type or upload? | all free text and one file | validation schemas and limits |
| 2 | What is the worst input you expect? | blank, huge, wrong type, script tags | length, type, range, encoding |
| 3 | Can someone call the API without the screen? | yes, anyone with a browser | server-side session and role checks |
| 4 | What should a failed login say? | "email or password is wrong", nothing more | no account enumeration |
| 5 | Must a user be able to delete their data? | yes, later; soft delete now | deletion rule and a backlog item |

Hard limit: two rounds. Unknown answers go under `## Assumptions` in
`docs/5-safety/architecture.md` with the safe default chosen. Never choose "everyone can read"
as a default.

## The data-visibility matrix

This is the main artifact of the step. One row per table, one column per role. Write the rule,
not a feeling.

| Table | Visitor | User | Owner-admin | Enforced by |
|---|---|---|---|---|
| `products` | read active | read active | read/write | public read filter + role check |
| `orders` | none | read/write own | read all, no edit | `customer_id = session.user_id` |
| `order_items` | none | read/write via order | read all | join through the owned order |
| `customers` | none | read/update own | read all, delete | `id = session.user_id` |

Rules that make the matrix real:

- **Default deny.** A table not in the matrix is closed, not open. Adding a table means adding a
  row in the same change.
- **The owner column is the filter.** `owner_id`, `tenant_id` or `customer_id` comes from the
  session, never from the request body. `WHERE id = :id AND owner_id = :session_user`.
- **Load, then check.** Fetch the row, compare its owner with the session, then act. Do not trust
  an id in the URL to be yours (IDOR).
- **Roles are server-side.** A hidden button is not a permission. Every handler re-checks the
  role from the session, not from a client flag.
- **Soft-deleted rows are invisible** to every query except the admin's restore view.
- **Tenancy scopes every query.** With more than one organization, the tenant comes from the
  session and appears in every read and write.
- **Aggregates leak too.** A count, an export or a search result must use the same filter as the
  list it summarizes.

## Authentication, without inventing crypto

- **Use a maintained library**, or the chosen host's auth, that stores sessions in the database
  you already run. Record the name, version and date in the safety document. Do not hand-roll
  password hashing, token signing or session parsing (R9).
- **Passwords** are hashed by the library with a current algorithm (argon2id or bcrypt), never
  encrypted, never logged, never returned in a response.
- **Sessions** live in an `HttpOnly`, `Secure`, `SameSite=Lax` cookie. No session token in
  `localStorage`; a script on the page can read it.
- **Sign-up** verifies the email before the account can act, when email is part of the product.
- **Login errors** are identical for "no such user" and "wrong password".
- **Logout** destroys the server session, not just the cookie in the browser.
- **Password reset** uses a single-use, expiring token; the response is the same whether or not
  the email exists.
- **Roles** are stored on the user row or a membership table and checked on the server.

## Secrets

- `.env` is in `.gitignore`; `.env.example` lists every variable with a fake or empty value.
- One set of values per environment. A local secret is not a production secret.
- A variable is either server-only or deliberately public. A public prefix (`PUBLIC_`,
  `NEXT_PUBLIC_`, `VITE_`) means it ships to the browser; no key or connection string may carry
  it.
- The agent never receives a production secret. The founder sets it in the host's secret store;
  the agent reads only the variable name.
- If a secret reaches git: revoke it first, then rotate, then clean history. Deleting the commit
  is not enough; assume it was read.

## Database exposure

- Locally, bind to `127.0.0.1`; never expose the port on `0.0.0.0` "for convenience".
- Hosted, use the private/internal connection string with TLS required; the public connection is
  off unless the host has no private option, and then it is IP-restricted.
- Two database users: a migration user that may change the schema, and an app user that may only
  read and write rows. The app never runs DDL at runtime.
- If the host exposes the database through its own API (row-level security), those rules must
  mirror the matrix. Two sources of permission are one source of bugs; write which one is
  authoritative.

## Validation at every boundary

- **One schema per input**, shared by the form and the handler when the stack allows it (for
  example Zod in TypeScript). The server always parses again; a client-only check is decoration.
- **Check** required, type, length, range, enum membership and format. Normalise before storing:
  trim, lowercase email, integer cents.
- **Reject unknown fields** (strict schema) so a request cannot set `role`, `owner_id` or
  `price` that the form never showed (mass assignment).
- **Ownership is not validation.** A well-formed `owner_id` from the body is still an attack;
  take it from the session.
- **Errors** are field-level and useful to the user, generic for auth, and never include a stack
  trace, SQL or a secret.
- **Files**: check type and size, store outside the web root, generate the name, serve through a
  handler that checks permission.
- **Logs** record the event and an id, not the password, token, full card number or health note.

## Procedure

1. **List the roles** in the founder's words: visitor, user, staff, owner. Fewer is better.
2. **Fill the matrix** for every table in the ERD, including junction tables. Write "none" where
   nothing is allowed.
3. **Mark public paths** explicitly. If the list is empty, write "none".
4. **Choose the auth approach** and record name, version and date. Prefer the maintained library
   over a custom one.
5. **Write three server helpers**: `requireUser()`, `requireRole(role)`, `ownedBy(session)`.
   Every handler uses them; no handler reads the session ad hoc.
6. **Write one schema per input** and call it on the server before touching the database.
7. **Do the secret pass**: `.gitignore`, `.env.example`, a repository search for keys, and a
   check that no public-prefixed variable holds a secret.
8. **Do the database pass**: bind address, TLS, two users, least privilege, and who can reach the
   port.
9. **Attack your own work**: five requests — no session, another user's id, wrong role, invalid
   payload, oversized field. Each must fail with the right status and no data leak. Paste the
   real output into the document.
10. **Write `docs/5-safety/architecture.md`** with the matrix, the auth choice, the secret rule,
    the database rule and the five test results.
11. **Update `docs/STATE.md`** and hand off; step 6 needs these variables and this connection
    rule.

## Output shape

`docs/5-safety/architecture.md`:

````markdown
# Safe baseline

Covers: B1, B2, B3. Roles: visitor, user, owner-admin.

## Data visibility matrix

| Table | Visitor | User | Owner-admin | Enforced by |
|---|---|---|---|---|
| `products` | read active | read active | read/write | public filter; role check |
| `orders` | none | read/write own | read all | `customer_id = session.user_id` |
| `order_items` | none | read/write via order | read all | join through owned order |
| `customers` | none | read/update own | read all | `id = session.user_id` |

Default: deny. A table not listed here is closed.

## Authentication

- Library: <name, version, date>. Sessions in <table>, cookie `HttpOnly; Secure; SameSite=Lax`.
- Passwords: <algorithm>, never logged.
- Roles: <where stored>, checked on the server in every handler.
- Reset: single-use token, 30 minutes, same response for unknown email.

## Secrets

- `.env.example` lists: `DATABASE_URL`, `SESSION_SECRET`.
- No secret in git; production values live in <host secret store>.
- Public variables: <list or "none">.

## Database

- Local: `127.0.0.1:5432`, container volume.
- Hosted (step 6): private connection, TLS required, app user cannot run DDL.
- Authority for permissions: <API only | database row rules>, because <reason>.

## Validation

- One schema per input at `<path>`; server re-parses every request.
- Unknown fields rejected.
- Files: type, size, random name, served through a permission check.

## Adversarial checks

| Attempt | Expected | Actual |
|---|---|---|
| No session, `GET /orders` | 401 | <real output> |
| User A reads user B's order | 404 | <real output> |
| User calls admin route | 403 | <real output> |
| `quantity: -1` | 400 with field error | <real output> |
| 1 MB name field | 400 | <real output> |

## Assumptions

- <default taken, and what would change it>
````

## Exit criteria

- [ ] Roles are listed, and the matrix covers every table and every role.
- [ ] Default deny is written, and a new table has a matrix row in the same change.
- [ ] Every read and write filters by the session's owner or tenant, never a body value.
- [ ] Authorization is checked on the server in every handler; a hidden button is not counted.
- [ ] Auth uses a maintained library; no hand-rolled hash, token or session parser.
- [ ] Session cookie is `HttpOnly`, `Secure`, `SameSite=Lax`; no token in `localStorage`.
- [ ] Login and reset responses do not reveal whether an account exists.
- [ ] `.env` is ignored; `.env.example` lists names only; a repository search found no secret.
- [ ] No secret sits behind a public variable prefix.
- [ ] The database is not publicly reachable; the app user cannot change the schema.
- [ ] Every input has a server-side schema; unknown fields are rejected; money is integer cents.
- [ ] Logs contain no password, token, card number or health detail.
- [ ] Five adversarial requests were run, and their real output is in the document.
- [ ] `docs/5-safety/architecture.md` is complete and `STATE.md` points to it.

## Hand off

- Next: step 6. It reads this document for the environment variables, the connection rule and the
  list of public paths. If the host cannot meet the database rule, the host is wrong, not the
  rule.
- Step 7: every slice copies its matrix row into the slice note and adds one authorization test.
  A slice that adds a table without a matrix row is not done.
- Step 9: backup and restore follow the same access rule; a backup is as sensitive as the
  database.
- Step 10: rate limits, one alert and a cost model. An audit log, WAF or pen test is out of scope
  for v1; record that as a decision, not a promise.

## Common failures

| Smell | What it means | Fix |
|---|---|---|
| A table missing from the matrix | nobody decided who reads it | add the row; default deny until then |
| Owner id read from the request body | the client chooses whose row it edits | take it from the session |
| `WHERE id = :id` with no owner filter | one guessed id reads another user's row | add `AND owner_id = :session_user` |
| Admin only hidden in the UI | the route is open to anyone | server-side role check on every handler |
| A secret in `NEXT_PUBLIC_*` | the key ships to every browser | move it server-side and rotate it |
| `.env` committed "for the demo" | the secret is in history | revoke, rotate, clean history |
| Session token in `localStorage` | any script can steal it | `HttpOnly` cookie |
| Hand-rolled password hashing | a subtle bug is a breach | library, argon2id or bcrypt |
| "We will add validation later" | the first route writes garbage | schema on the server now |
| A 500 with a stack trace | internals leak to the user | generic error, details in the log |
| Public database port "to test" | the whole dataset is on the internet | `127.0.0.1` locally, private hosted |
