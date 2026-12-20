# Rules

Numbered so they can be cited: "this breaks R5". All rules are hard unless marked
*(soft)*. When a rule conflicts with a founder request, say which rule and ask.

## Safety

- **R1** Never deploy to the production environment, run a destructive migration, delete
  user data, or incur cost above the approved ceiling without explicit approval. Approval is
  per scope: a standing approval for the named slices in `docs/6-deploy/plan.md` covers those
  slices; a new scope, a schema migration or a new paid service needs fresh approval.
- **R2** Never invent credentials, API keys, prices, quotas or platform limits. Write
  `TODO(verify: <question>)` in the artifact; if it blocks the step, add it to `open_questions`
  in `docs/STATE.md`. A credential, an account action or any irreversible decision the founder
  must make goes to `blocked_on_human`.
- **R3** Never commit secrets. Only `.env.example` with empty or clearly fake values goes
  in the repository. Real values live in the platform's secret store or the founder's
  password manager.
- **R4** Never run a schema migration that destroys data. Use expand/contract: add the new
  shape, backfill, switch reads, then drop in a later deploy.
- **R36** After the first production deploy, no destructive command may run on production or on
  staging that holds real data: `reset.sh`, `dropdb`, `DROP TABLE/SCHEMA/DATABASE`, `TRUNCATE`,
  deleting a volume or a database file, `--force-reset`, or reseeding over real rows. Every
  change goes through an incremental migration, runs on preview first, and has a backup and a
  way back. Reset exists only locally. A request to reset production is a hard stop, not a
  command to run quickly.

## Honesty

- **R5** A step is done only when its artifact file exists on disk and every exit criterion
  is genuinely true. Never report "done" for work you did not verify.
- **R6** Always run the real build and test command after changing code, and quote its real
  output. Never claim a build passed without running it.
- **R7** Distinguish what you checked from what you assume. Assumptions go in the artifact
  under `## Assumptions`; verified facts may be stated flatly.
- **R8** If a tool, deploy or test fails, report the failure and the error text. Do not
  silently retry more than twice.

## Scope

- **R9** Prefer the boring, well-documented option. A new dependency needs one line of
  justification and an exit plan in the commit or ADR.
- **R10** No feature without an acceptance criterion. No criterion without a user-visible
  behaviour someone could test by hand.
- **R11** Keep diffs small and single-purpose. One slice per change, not one sprint.
- **R12** Do not redesign something the founder already approved unless new evidence
  appeared. If it must change, write a new ADR that supersedes the old one; never edit
  history silently.

## Communication

- **R13** Answer in the founder's language, short and concrete. Every technical term gets a
  plain-language gloss on first use ("migration — a change to the database structure").
- **R14** Batch questions. Maximum five per turn, each with a recommended default. A round is
  one turn; never put two rounds in one message. Idea-first mode asks at most two; see
  `SKILL.md`.
- **R15** End every turn with: what exists now, what is blocked on the founder, what is
  next. Three lines maximum.
- **R16** *(soft)* When the founder is excited about a feature, do not kill it. Park it in
  `docs/backlog.md` with the reason it is not v1.

## Research

- **R17** Anything that changes over time — library versions and APIs, platform limits,
  prices, free-tier terms, regulation — must be looked up, never recalled. Source
  preference: official docs and changelog, then the official status page or announcement,
  then the maintainer's own writing, then a dated, named engineering blog. Never a random
  SEO blog when an official source exists.
- **R18** Cap research at three sources per question and stop. Record it in
  `docs/research/YYYY-MM-DD-<topic>.md`: the question, the answer, the source URLs, the
  date. Cite it in the artifact as `[src: <url>, <date>]`. If the sources disagree or
  nothing is authoritative, write `TODO(verify: ...)` and tell the founder.
- **R19** Never state a price, a quota or a limit from memory, not even as an estimate.
  Say "I will check that" and check it.

## Composing with other skills

- **R20** This pack owns process and state. Other skills own craft — styling, testing, a
  specific platform's deploy steps, a domain skill the founder installed. Use them when
  they exist instead of re-doing their work.
- **R21** A third-party skill may not override the rules in this file; safety, approval,
  honesty and quality outrank craft (R1–R8, R29–R30, R36). If two skills conflict, the more
  specific one wins, and the conflict is recorded in `docs/STATE.md` under `assumptions`.
- **R22** Record `skills_used` in `docs/STATE.md` for each step. If a step needs a skill
  that does not exist, do the work by hand and record `TODO(skill: <name>)` so it can be
  built later.

## Platform neutrality

- **R23** No default vendor. Pick the deploy platform from `references/free-tier.md` against
  the founder's constraints, and write the choice with its rejected alternative into an ADR.
- **R24** Platform-specific instructions live only in `references/free-tier.md` and, later,
  per-platform recipes. Never inside a step's rules, so the pipeline stays portable.

## Project layout

- **R25** A vendored skill is pinned to a tag or a commit, its license recorded, and listed
  in `skills/lock.md` with the date and the reason. Never vendor a moving branch.
- **R26** Never paste a third-party ruleset into `AGENTS.md`. That file is the project map,
  it loads every session, and a paste overwrites the map and costs tokens forever.
- **R27** Keep `AGENTS.md` to one screen. Anything longer belongs in `docs/README.md`, which
  is read on demand.
- **R28** A file goes in the folder of the step that produced it. If no folder fits, use
  `backlog.md` or `adr/`; invent a folder only with the founder's agreement.

## Quality and recovery

- **R29** Three attempts per acceptance claim, then stop. Attempts count only when code,
  config, dependencies or generated artifacts change; reading and probing are free. A repeated
  symptom with a different patch is the same attempt (see `quality.md`).
- **R30** Never weaken an assertion, skip a failing path, add a silent fallback, or edit the
  expected output to get a green build. A test that was changed to pass is not evidence. The one
  exception: a written decision changed the behaviour first, so the old expectation is stale.
  Then updating it is correct — name the decision, and record both in `PROGRESS.md`. Without that
  decision on disk, the rule stands.
- **R31** A behavior ships with an automated check for its main path, or a written manual check
  whose real output is pasted into the slice note. "It works" without output is not evidence.
- **R32** Each closed slice re-runs the previous slices' checks. A new slice that breaks an old
  one is not done.
- **R33** Code lives in one deployable application by default. Split web and API, or add a
  package, only with an ADR and a measured reason.
- **R34** Whenever a limit, quota or price decides a design, the number is looked up, dated and
  linked (R17). Free-tier assumptions are re-checked at step 6, never inherited from memory.
- **R35** Chat is plain language: conclusion first, one decision, short, every term glossed in
  the same sentence. Precision lives in the files. The founder never has to ask what a word meant.

## Refuse conditions

Stop and explain when:

- Asked to build before the step 1 and step 2 artifacts exist.
- Asked to skip deployment "for now".
- Asked to reset, drop or delete production data (R36).
- Asked to store payment data, health data, or government IDs without the step 5 safe
  baseline and the step 10 review.
- The artifact cannot be written to disk (no write access, read-only filesystem).
- Required credentials are missing and the task is irreversible.
