---
name: Ship 0 — Access
description: Step 0 of the pipeline. Record where the product will run, start local version control, and write the account checklist that step 6 executes. Load when STATE.md is at step 0, or when a later step needs a new token.
---

# Step 0 — Accounts and access

The first step is not about the product. It answers one question before any product work: will
this run only on this machine, or online for other people? That answer changes the database
engine at step 4 and the deploy route at step 6.

Keep this step small. Do not open accounts yet, and do not pick a platform. Steps 1–5 need no
account: the database runs locally and the code runs locally. The founder opens accounts in one
sitting at step 6, when the first deploy needs them, from the checklist this step writes.

Do not **record** an email, a phone number or a plan. You still need an email to sign up, but the
kit does not store it, and every field written down is a field that can leak. Most projects use
free tiers, so "which plan" is answered at step 6, by the actual limits.

## Load when

- `docs/STATE.md` has `step: 0`.
- A later step needs a new token (step 6 deploy, step 9 backup): reuse the checklist below
  there, do not reopen this step.

## Inputs

- `docs/STATE.md`. Nothing else: there is no brief yet, so no platform can be chosen honestly.

## Ask before you build

Two questions, one batch, each with a default. In idea-first mode, ask these two and no more;
the first product draft belongs to step 1.

| # | Question | Default | What the answer changes |
|---|---|---|---|
| 1 | Will this run only on your machine for personal use, or online so other people can open it? | online | whether step 4 keeps a hosted-compatible engine, and what step 6 does |
| 2 | Do you already have an account on GitHub or GitLab (the sites that store code)? | no; the checklist includes creating one | whether step 6 starts with signing up or with connecting the repository |

Every project uses Git on the machine, local or online. A remote account adds backup, previews
and a deploy trigger; it is not what makes version control exist. Skip question 2 when the answer
is local. Ask nothing else here: budget, deadline and features belong to step 1.

## Rules that do not bend

- **Accounts belong to the founder.** Their name, their recovery. The agent never signs up with
  its own address. No email is written to a file.
- **The agent never receives a password.** Not in chat, not in a file, not "just this once". If
  one arrives, say so, and change it before continuing.
- **Create a token only when needed.** One fine-grained token, one repository, minimum scope,
  visible expiry, and a revoke step written down. If the platform connects the repository through
  its own login, do not create a long-lived token at all.
- **Version control is not hosting.** A local project still has local Git. A remote account only
  adds backup, previews and a deploy button.
- **No secrets under `docs/`.** `access.md` records where a secret lives, never what it is.

## Where it can run

**GitHub Pages is static.** It serves files from a repository and nothing else: no server, no
database, no password check. A project site also lives under `/<repo>/`, and a deep link such as
`/product/3` returns 404 unless the app uses hash routing or ships a `404.html` fallback. So
"runs on GitHub" means one of two things: a static demo on Pages, or code on GitHub with a server
somewhere else. Ask which one, and record it in `access.md`. If the first version needs a real
database, Pages is not where it runs.

Git only stores code; it does not serve a server by itself. A deploy platform or a CI pipeline
(automatic checks and builds on every push) turns the repository into a URL. For a static site,
GitHub Pages or Cloudflare Pages can serve the repo directly. At step 0, confirm the intent;
step 6 chooses the exact route.

| Intent | Means | Account | Step 6 does |
|---|---|---|---|
| Local, personal | runs on this machine, no public URL | none; local Git | proves a launch the founder can perform, skips the hosted deploy |
| Local, browser-only | static files; every row lives in this browser's storage, no server process | none; local Git | proves a double-click launch and the browser store; step 4 has no engine to run |
| Online, Git + platform | push to GitHub/GitLab; Vercel, Render, Cloudflare or Netlify builds and serves | Git account | connects the repo, creates a hosted database |
| Online, Git + own CI | a deploy workflow to a host you run | Git account | writes the CI and configures the host |
| Online, no Git | CLI (the provider's command-line tool) deploy from this machine | platform account | documents the CLI deploy; no previews, no one-click rollback |

Step 0 records only local or online, and whether a remote Git account exists; the rows are the
routes step 6 may take.

**Two local shapes, not one.** A local product may run as a small server with a database file, or
entirely in the browser with no server at all. The second shape changes steps 4, 5 and 6: there is
no engine to install, no role to deny, and nothing to migrate except the browser store's own
schema. Ask which one is meant when the idea is a page rather than a tool with files on disk; a
wrong guess here costs a rewrite at step 4.

These three shapes decide steps 4 and 6, so fix them here:

| Shape | Where the data lives | Step 4 chooses | Step 6 proves |
|---|---|---|---|
| Local with a server | a database file on this machine | SQLite or local Postgres | the double-click file opens the app and data survives a restart |
| Local, browser-only | in the browser (IndexedDB) | no engine to install | reload the page and the row is still there |
| Online | hosted database, same engine as local | an engine the host can carry | the real URL, migrations, `/api/health`, the smoke test |

The platform → database → config file table (`render.yaml`, `vercel.json`, `wrangler.toml`,
`docker-compose.yml`) is in `references/free-tier.md`. Step 0 fixes the shape, not the brand;
step 6 chooses the host and checks the limits that day.

A local project is valid: it still uses local Git for history and backup. It has no public URL,
so step 6 skips the hosted deploy and steps 9–11 use the local profile: back up and restore the
local database, start it the way the founder will, and hand over the running app. For a
non-technical owner that handover is a double-click file (`.cmd` on Windows, `.command` on macOS)
with the command inside it, never a command to paste.

If it might go online later, tell step 4 to keep the database engine hosted-compatible. Moving
a local SQLite file to a hosted database is a migration, not a switch.

## Procedure

1. **Ask the two questions** and record the intent (local or online) and whether a remote Git
   account exists.
2. **Start version control.** Every project gets Git: `git init` if missing, a `.gitignore`, a
   first commit.
3. **Write `access.md`** in the shape below: the intent, the local Git row, no secret.
4. **Write the step-6 account checklist**: which kind of service (the vendor is chosen at step 6),
   why, which of the founder's inboxes to use (the address is not stored), what to turn on (2FA —
   two-step login), and how to revoke it. Name the kind now, never invent a platform before the
   brief. One line per service, in `access.md`.
5. **Prove the file has no secret**: search for `ghp_`, `github_pat_`, `sk-`, a `postgres://`
   with a password, and long random strings. Any hit is a finding, not a false positive.
6. **Hand off the checklist**: say the accounts are opened at step 6, in one sitting, and that
   steps 1–5 need nothing.

## Output shape

`docs/0-intake/access.md`:

```markdown
# Access

Owner: <name>. Every account below is in the owner's name.
Checked on: <date>.

| Service | Configured | Secret lives in | Expires | Revoke |
|---|---|---|---|---|
| Local Git | repo initialized, `.gitignore`, first commit | none | — | delete `.git` |
| Remote Git | not opened yet; checklist ready for step 6 | — | — | — |

Proof: `<the command that shows the repository exists, and its real last line>`.

No email, phone number or plan is recorded here. Only where the secret lives. The rows above are
examples; keep one row per account or tool actually used. The proof line is what makes the local
Git row true: without it, "repo initialized" is a claim.

## Accounts to open at step 6

| Service | Why | Turn on | Revoke |
|---|---|---|---|
| Remote Git (for example GitHub) | code, previews, deploy trigger | 2FA | account settings → sessions |
| Deploy host (chosen at step 6) | serves the app | 2FA | dashboard → account |

All sign-ups use the founder's own inbox; the address is not written here.
```

Then:

```markdown
## Intent

<local | online>, with remote Git: <yes | no>, because <one line>. Cost of the alternative: <what would be lost>.

## Not opened yet

Remote Git account, deploy platform, hosted database and domain — opened at step 6, when the
brief exists. Steps 1–5 need no account.
```

## Exit criteria

- [ ] The intent is chosen and written, with what the alternative costs.
- [ ] Local Git exists: `git status` shows a clean repository, the first commit exists, and the
      proof line records the command and its real output.
- [ ] The step-6 account checklist exists: one line per service, with 2FA and a revoke step.
- [ ] No token was created at this step; every later token gets an expiry and a revoke step.
- [ ] `access.md` contains no secret value, no email, no phone number and no plan, and records
      the date the access was checked.
- [ ] If the project is local-only, that is recorded in `STATE.md` assumptions, and step 4 was
      told whether the project might go online later.

## Hand off

- Next: step 1, `stages/1-idea.md`.
- Accounts are opened at step 6, in one sitting, from the checklist. Until then no token exists.
- `access.md` is not read again until a token expires or step 6 adds a row.
- A local-only or no-Git choice lives in `STATE.md` assumptions, so no later step pretends
  previews or a production URL exist.
- Step 6 has two profiles: hosted and local. The local profile skips the hosted database, hosted
  CI and public URL; steps 9–11 adapt in the same way.

## Common failures

| What happens | Why it is wrong | Do instead |
|---|---|---|
| Opening accounts at step 0, before the product is understood | paperwork before the product, and a platform guessed with no brief | record intent, open accounts at step 6 |
| A password or token is pasted into chat | it is now in the transcript and the logs | stop, tell them to revoke and reissue, then continue |
| The agent creates the account with its own email | the founder cannot recover it | the founder signs up; the agent only explains |
| A classic token with full account scope | one leak is the whole account | fine-grained, one repo, expiry |
| A long-lived token when the platform already connects via login | an unused credential is pure risk | skip the token; use the platform connection |
| "Access works" with no command | unverified | run the command, paste the output |
| Choosing the deploy platform now | it is a guess without a brief | leave it to step 6, and say why |
| Recording email, phone or plan "just in case" | data with no use is data that can leak | record only where the secret lives |
| Assuming every project must be online | some are personal and local | ask where it runs first |
| Assuming local means no version control | history and backup are lost on the first mistake | `git init` even for a local project |
| Local now, SQLite later, online after that | a database migration became a surprise | tell step 4 if online is possible |
| "Runs on GitHub" taken as "has a server" | Pages serves files only, and deep links 404 | ask Pages-static or code-only; record the choice |
| "One command" handed to a founder who avoids the terminal | the product needs a terminal to open | hand over a double-click launcher, with the command inside |
| "Repo initialized" with no command output | an unverified claim, and the next step builds on it | paste `git log --oneline -1` into the proof line |
