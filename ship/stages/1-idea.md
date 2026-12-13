---
name: Ship 1 — Idea and scope
description: Step 1 of the pipeline. Turn a vague wish into a brief with a user, a job, a number and three non-goals, plus a brand with two bans. Load when STATE.md is at step 1.
---

# Step 1 — Idea and scope

Most projects fail here, quietly: the brief is a feature list, the user is "everyone", and
success is "it works". Then every later step guesses, and the guesses disagree.

## Load when

- `docs/STATE.md` has `step: 1`.
- A later step proposes a feature that is not in the brief. Stop, and read this file again.

## Inputs

- `docs/0-intake/access.md`.
- Anything the founder already wrote, said, or showed. Quote it; do not paraphrase it into
  something tidier.

## Ask before you build

Rounds of at most five questions, each with a recommended default. A round is one batch, not a
drip.

**One test decides whether a question is allowed:** would two different answers produce
different text in `brief.md` or `brand.md`? If no, drop it. "What is your favourite color" is
allowed only because it lands in `brand.md` as a token.

**One test decides when to stop:** you can write every section of the brief, and the next
answer would edit no line of it. That is "enough". Not "the founder is tired" and not "the
agent ran out of ideas".

**Ask about the past, not the future.** "Would you use this?" earns a polite yes and no
information. "When did this last happen, and what did you do?" earns a date, a workaround and a
cost. Every question here is about something that already happened, except the metric, which is
a target the founder chooses.

Hard limit: three rounds, one per turn. If something is still unknown after three, write it under
`## Assumptions` with the default you chose, and continue. An assumption that is written down
can be corrected; a question that is never asked cannot.

**Idea-first.** Most founders hand over one paragraph and no answers. Do not run three rounds
on them. Draft `brief.md` and `brand.md` from that paragraph using the defaults below, put every
guess under `## Assumptions`, then ask two questions: what is wrong in the draft, and which of
the proposed non-goals must change. Rewrite from the correction. Use the rounds below only when
the founder wants to be interviewed or the correction opens a real gap.

### Round 1 — problem and user

| # | Question | Default | Why it changes the artifact |
|---|---|---|---|
| 1 | Who exactly has this problem? One person, described by their situation, not "everyone". | the smallest group the founder already knows | the whole brief, the metric and the first screen |
| 2 | What do they do today instead? | "by phone / by chat / on paper" | a product that beats nothing is not a product |
| 3 | How often does it happen, and what does one occurrence cost them? | weekly, a few minutes and some mistakes | whether the problem is worth a product |
| 4 | What is the one job they hire this for? Finish the sentence: "when ___, I want to ___, so I can ___." | derived from 1–3 | the first behavior in step 2, and every table in step 3 |
| 5 | Who is explicitly **not** the user in v1? | a second group the founder mentioned | a non-goal, and a whole set of features you avoid |

### Round 2 — success, scope, constraints

| # | Question | Default | Why it changes the artifact |
|---|---|---|---|
| 1 | What number tells you this worked, and by when? | "N real uses by <date 8 weeks out>" | step 10 measurement, and whether v1 is even finished |
| 2 | Name three things this will never do. | the three features the founder mentioned but do not serve the job | scope control; each one becomes a non-goal |
| 3 | What is the budget, including zero? | zero, free tiers only | the platform choice at step 6 |
| 4 | Who operates it after launch, and how many hours a week? | the founder, under two hours | how much automation and documentation is needed |
| 5 | Does it store a name, phone, email, address or payment data? | yes, name and phone | whether a policy page is required at step 10 |
| 6 | Does anyone outside this conversation impose a requirement: a lecturer, a client, a boss, a rule? Who checks it, and when? | none | a line under Constraints, a risk, and sometimes a route change at step 6 |

### Round 3 — brand, only if not already answered

Three reference sites, one personality sentence, a primary color, one font, two hard bans.
Derive tokens from these; do not ask about hex codes. In idea-first mode, choose all five from
the idea and show them as a proposal; ask only if the founder already has a brand.

### Worked example — a small online shop

Not a different question bank: the same five axes, made concrete.

| Axis | The exact questions |
|---|---|
| Problem and user | Who buys — local regulars, or strangers from search? How do they find you today? |
| Job | When they want X, they need to see the price, the stock and the delivery time, then pay. |
| Scope | Physical or digital goods? How many products at launch (10, 100, 1000)? Stock counted or unlimited? |
| Constraints | Online payment or cash / bank transfer on delivery? Who ships? Returns? Invoice needed? |
| Metric | Ten paid orders by <date>, or zero failed orders out of the first fifty? |

Answers become non-goals just as fast: "no customer accounts in v1", "no discount codes", "no
second language". Each non-goal is a week not spent.

## Procedure

1. **Restate.** One sentence: "So this is a ___ for ___, so they can ___. Right?" A "no" here
   is cheaper than a wrong brief.
2. **Draft** the whole brief and `brand.md` from the founder's words and the defaults, before
   asking anything. Mark every guess under `## Assumptions`.
3. **Correct it.** Ask what is wrong and what must change; rewrite only those lines. In
   answers-first mode, run Round 1 and write the problem and user sections, then Round 2 and
   Round 3, writing each section as you go.
4. **Read it back.** Ask the founder to read the brief and mark one line that is wrong. If no
   line is wrong, ask which line is the weakest. Fix that one.
5. **Stranger test.** Read the brief aloud to someone who was not in the conversation. If they
   cannot repeat the product in one sentence, rewrite the problem sentence.
6. **Record assumptions.** Every default you took without asking goes under `## Assumptions`,
   one line each, with what would change if it is wrong.

## Output shape

`docs/1-idea/brief.md`:

```markdown
# <Project>

## Problem
<one sentence: who, what hurts, how often>

## User
<one person, described by situation. Not "everyone".>

## Job
When <trigger>, they want to <action>, so they can <outcome>.

## Today
<what they do instead, and what it costs them>

## Success
<number> by <date>. Measured by <how, and where the number comes from>.

## Non-goals
1. <not this>
2. <not this>
3. <not this>

## Constraints
Budget: 0. Operator: <who>, <hours/week>. Data: <what personal data is stored>.
Language: <UI language>. Deadline: <date or none>.

## Assumptions
- <default taken>, because <reason>. If wrong: <what changes>.
```

`docs/1-idea/brand.md`:

```markdown
# Brand

Reference sites: <3 links, and one line about what is liked in each>
Personality: <one sentence>
Primary color: <hex or name>
Font: <one family, with a fallback>
Bans: 1. no <thing>  2. no <thing>
```

`docs/1-idea/system-map.md` (optional, recommended in idea-first mode):

**System map.** When the founder cannot read the brief back, write the map instead: four classes
— actor, action, record, service — as tables from `references/ontology.md`, plus the seven
competency questions. Five to nine rows, the founder's words, no technology. Run
`scripts/check-map.sh`. Ask one question — "which row is wrong, missing, or should not be there?"
— and change only that row. Steps 2 and 6 raise the file to M1 and M2.

## Exit criteria

- [ ] The problem is one sentence and names a real group of people.
- [ ] The metric has a number and a date.
- [ ] Three non-goals exist, and each one would have cost at least a day.
- [ ] Budget is written, even when it is zero.
- [ ] The stranger test passed.
- [ ] `brand.md` has color, font and exactly two bans.
- [ ] If `system-map.md` exists, `check-map.sh` passes and every row is in the brief or marked out of scope.
- [ ] Every unasked default is under `## Assumptions`.

## Hand off

- Next: step 2, `stages/2-behavior.md`. One behavior per job, plus one per non-goal that could
  sneak back in.
- If a later request contradicts the brief, do not edit the brief silently. Ask, then record
  the change as a new line and a `PROGRESS.md` entry.

## Common failures

| Smell | What it means | Fix |
|---|---|---|
| The brief lists features | the problem was never found | ask question 1 and 2 again, rewrite |
| "Everyone" is the user | no screen, no message, no metric can be chosen | narrow to one described person |
| "Increase sales" as metric | nothing to read in 30 days | a count and a date |
| No non-goals | scope grows every turn | three things the product will never do |
| A third party requires something the idea cannot do (a real database behind a static host) | the requirement is a constraint, not a preference; ignoring it fails at the demo | write it under `## Constraints`, name the risk and the check date, and confirm before step 6 |
| Brand is a mood board | the front end argues about taste forever | color, font, two bans |
| The founder answers "whatever you think" | idea-first is working as intended | take the default, label it under `## Assumptions`, and move; only money, legal and ownership need them |
