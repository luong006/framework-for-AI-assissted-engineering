---
name: Ship 2 — Behavior
description: Step 2 of the pipeline. Turn an idea into three to five testable behaviors with Given/When/Then criteria, before any table is drawn. Load when STATE.md is at step 2.
---

# Step 2 — Behavior

A feature is a label. A behavior is a promise you can check. This step converts one into the
other, so the database at step 3 is derived from behavior instead of guessed from nouns.

## Load when

- `docs/STATE.md` has `step: 2`.
- A later step proposes a screen that no behavior in `prd.md` asks for. Stop, and read this
  file again.

## Inputs

- `docs/1-idea/brief.md` — the job, the metric, the non-goals.
- `docs/backlog.md` — anything already parked.
- `docs/0-intake/access.md` only if a behavior needs an external service; it usually does not.

## Ask before you build

Rounds of at most five questions, one round per turn, each with a default. The same two tests as
step 1: an answer must change a line of `prd.md`, and you stop when the next answer would change
no line.

Hard limit: two rounds. This step is about making behavior concrete, not about discovering the
business. If a question is really about the market, it belongs to step 1, not here.

**Idea-first.** Draft the behavior list from the brief and the defaults below before asking
anything. Put guesses under `## Assumptions`, then ask one question: which behavior is wrong or
missing. Use the rounds below only when the founder wants to walk through the work.

**Every "must never" becomes a map row.** When a behavior forbids, requires or marks a transition,
add its `Constraints` row in `docs/1-idea/system-map.md` and re-run `scripts/check-map.sh` (M1).
The PRD stays the spec; the map is the view.

### Round 1 — walk the real work

| # | Question | Default | What it changes |
|---|---|---|---|
| 1 | Walk me through the last time you did this by hand. What did you touch first, what did you decide, what told you it was finished? | the job sentence from the brief | the behavior list, the order, and the fields |
| 2 | What must never happen? Double booking, a lost order, a wrong price, one person seeing another's data? | the worst outcome named in the brief | the unhappy paths, which carry most of the work |
| 3 | When it works, what does the person see on screen that tells them so? | a confirmation with the key detail | every `Then` clause; no `Then`, no behavior |
| 4 | Which part are you least sure will work? | the part that touches money, other people, or time | which behavior is built first |
| 5 | When it goes wrong today, what do you do? | call the person, fix it by hand | the recovery path and the error message |

### Round 2 — edges and permission

| # | Question | Default | What it changes |
|---|---|---|---|
| 1 | Who can do this — anyone, a signed-in person, or only you? | anyone for the main action; only you for the admin view | the data-visibility decision at step 5 |
| 2 | What is the smallest version that still counts as working? | one item, one day, one user | how the behavior is split |
| 3 | What can wait until after ten real uses? | everything not needed for the metric | one row in `docs/backlog.md`, with a trigger |
| 4 | How many at once — one person, ten, a hundred? | ten, one region | whether a uniqueness rule is needed now |
| 5 | Who may edit or delete, and what happens to the old value? | the creator may edit; deletion is soft | operations to split, and history fields |

Do not ask about colors, frameworks, tables or hosting. They belong elsewhere, and asking here
makes the founder think this step is a technical interview.

## Feature or behavior

| Signal | It is a feature | Rewrite as behavior |
|---|---|---|
| Contains "manage", "dashboard", "system", "support" | a bundle of unknowns | list the verbs, then take one |
| Has no trigger | describes a screen | add "when …" |
| Has no observable outcome | "the user can …" | name what appears, changes or is refused |
| Needs the word "and" to finish | two behaviors wearing one name | split it |
| Cannot be checked in under a minute | too big or too vague | split until it can |

A behavior has three parts: **trigger** (when), **rule** (only if), **observable outcome**
(then). Missing any one, it is not ready.

## Two ways to write a criterion

Use the format that fits the claim, not one format for everything.

- **Given/When/Then** when the result depends on prior state or sequence: availability, a hold
  that expires, a second person arriving, a permission.
- **A rule list** when the constraint holds whatever the state: the price is stored in cents,
  the file is under 5 MB, the reference is six characters.

One `When` per scenario. Two actions means two scenarios, or a scenario that has quietly become
a test script (and a bug report waiting to happen).

Three to seven criteria per behavior. Fewer than three usually means the unhappy paths were
never discussed; more than seven usually means it is two behaviors, and the criteria are the
split.

## How many behaviors v1 may have

**Five is the default ceiling.** Not a law: a number small enough to build, test, deploy and
demonstrate one per turn, and small enough that the founder still recognises the product at the
end. A booking product fits in five: see availability, hold, confirm, cancel, owner sees today.
A shop fits in five: browse, add to cart, checkout, pay, confirmation.

Above five, cut by what teaches the most per week, not by what is easiest. Each surviving
behavior must be one that, if it fails, would change the product decision. Everything else goes
to `docs/backlog.md` with the trigger that would bring it back.

If the founder insists on more, write the reason in `prd.md` and add the cost: each extra
behavior is a week that the metric waits. The ceiling is a default that can be overridden in
writing, never a rule that gets silently broken.

## Where the edge cases go

Pick the ones that matter commercially or operationally: double booking, payment failure,
duplicate submission, expired hold, permission denial, empty state. Park the rare ones in the
backlog with the sentence "revisit when real usage shows it".

A behavior with no unhappy path is allowed only when none exists. Say so in one line. Silence
reads as "not thought about".

## Procedure

1. **Restate the job.** One sentence, from the brief. If it names two jobs, the brief is not
   finished; go back to step 1.
2. **List candidates as features.** Everything the founder expects, in their words. No editing
   yet.
3. **Convert each to a behavior**, using the table above. Merge duplicates, delete anything
   that serves no job.
4. **Write the criteria.** Main path first, then the paths that would embarrass the product.
5. **Split until each behavior has three to seven criteria and one `When` per scenario.** Use
   the split patterns: workflow steps, operations (create / view / edit / cancel), business
   rule variations, data variations, simple before complex, defer performance.
6. **Order by risk and learning**, not by ease. The first slice is the one that could prove the
   idea wrong.
7. **Take the top five.** Move the rest to `docs/backlog.md`, each with a one-line reason and the
   trigger to revisit.
8. **Add the refusal behaviors.** For each non-goal that could sneak back (no accounts, no
   discounts, one language), write the behavior that proves it is absent: "Given no account,
   When a guest checks out, Then the order completes without a sign-up screen."
9. **Name the data each behavior forces.** Not a schema yet: the nouns and fields the behavior
   cannot work without. This list is the seed for step 3.
10. **Act it out.** Read each behavior to the founder and ask them to say what they would click
    and what they would see. If they hesitate, the behavior is not concrete yet.

## Output shape

`docs/2-behavior/prd.md`:

```markdown
# Behaviors

## B1 — <short name>
Story: As <user>, when <trigger>, I want <action>, so <outcome>.
Why first: <the risk or learning this buys>

Rules:
- <constraint that holds regardless of state>
Roles: <who may act; who is refused, or "one role">

Scenarios:
Scenario: main path
  Given <starting state>
  When <one action>
  Then <observable result>

Scenario: <edge or refusal>
  Given <starting state>
  When <one action>
  Then <observable result>

Scenario: <second edge, or the refusal path>
  Given <starting state>
  When <one action>
  Then <observable result>

Out of scope: <what this behavior does not do>
Data implied: <entity>: <field>, <field>; <entity>: <field>
Demo: <click path, under a minute>

## B2 — <short name>
…

## Parked

Everything considered and left out of v1 is in `docs/backlog.md`, one row each, with the trigger
that would bring it back. Do not keep a second copy of that table here.

## Open questions
- <question>, owner <who>, needed by <step>
```

Rules of the file:

- One screen for the behavior list. The founder reads `B1…B5` and nothing else.
- `## Parked` is a pointer, not a table. The backlog file is the only place a deferred idea is
  written, so "deferred" has one home and one trigger.
- Ids are stable. `B3` keeps its number for the life of the project, even if it is deferred, so
  the slice notes and the tests can cite it.
- **Every behavior names its roles.** Write who may act and who is refused — Guest, User, Admin,
  or the product's own roles — in one line under `Rules:`. A single-role product writes `one
  role`. Step 3 uses this list to check every role has a column or table; a missing role is a
  permission step 5 has to invent.
- Criteria describe what a user or an API client can observe, never a database row, a cache key
  or a function name.

## Exit criteria

- [ ] Three to five behaviors, or a written reason for more, with the cost named.
- [ ] Each behavior has three to seven criteria, and one `When` per scenario.
- [ ] Every behavior has at least one unhappy path, or one line saying why none exists.
- [ ] Every behavior names the data it implies, or says `no stored data`.
- [ ] Every behavior names the roles allowed and refused, or says `one role`.
- [ ] Every behavior has a demo that takes under a minute.
- [ ] Each non-goal that could sneak back has a refusal behavior.
- [ ] Every behavior was acted out end to end; where the founder could not, the agent walked it
      and recorded the gap under `## Assumptions`.
- [ ] Everything else is in `docs/backlog.md` with a trigger to revisit.

## Hand off

- Next: step 3, `stages/3-erd.md`. The `Data implied` lines are the input; every table must
  answer at least one behavior, and a table that answers none is deleted.
- If a later request adds a behavior, it does not enter `prd.md` silently. Add it as `B6`, note
  the date, and move one behavior out, so the ceiling still holds.
- If step 3 finds a behavior that no table can support, the behavior is wrong, not the table.
  Fix it here first.

## Common failures

| Smell | What it means | Fix |
|---|---|---|
| "Manage bookings" | a bundle of operations | split into view, create, cancel, reschedule |
| Fifteen criteria | two or three behaviors in one coat | split at the criteria |
| Two `When`s in one scenario | a test script, not a criterion | one scenario each |
| Only the happy path | the expensive half was skipped | ask "what must never happen?" |
| A behavior named after a screen | the job is missing | describe the trigger and the outcome instead |
| "The user can see their data" | no rule, no edge | who else can see it? what if there is none? |
| A new feature mid-step | scope creep | backlog it with a date and a trigger |
| The same deferral in `prd.md` and `backlog.md` | two lists drift, one is stale | keep the row in `backlog.md`; the PRD points at it |
| Criteria mention tables or endpoints | implementation leaked in | rewrite as something a person can observe |
| Five behaviors that are all easy | the risky one was avoided | reorder by what could kill the idea |
