---
name: Ship — Ontology
description: A small closed ontology for one product — four node classes, five fixed relation slots, seven competency questions and a checker. Load when prose is not landing, when the founder asks "what will this actually look like", or when the brief needs one shared picture before step 2.
---

# The system map

An ontology is a fixed vocabulary plus the constraints that make it checkable. This file gives a
product exactly that, small enough for a founder to read: four node classes, five fixed relation
slots that live in table columns, seven questions the map must answer, and a script that fails when
the map contradicts itself.

The honest label: a **lightweight closed ontology** for one product instance. It is not an upper
ontology, it does not infer new facts, and it does not model the world outside the product. What it
does is make the founder's idea precise enough to correct, and mechanical enough to check.

## What this is, and what it is not

| It is | It is not |
|---|---|
| a metamodel: four classes, five relations | a drawing tool with free arrows |
| an instance per product: rows in five tables | a shared vocabulary across products |
| closed-world: what is not written does not exist | open-world: absence means unknown |
| validated by `scripts/check-map.sh` | validated by a person saying "looks right" |

A picture alone is not an ontology. Grüninger and Fox (1995) made the test explicit: an ontology is
adequate only if it can answer the questions the application needs answered, and those questions
are written down first. That is why this file has seven competency questions and a checker, and
why the Mermaid picture is the last thing produced, not the model.

## When to draw

- The founder cannot repeat the brief in one sentence, but can point at a picture.
- The idea has more than one kind of user, or money on both sides.
- The founder asks "what will this actually look like?" before step 2.
- Someone outside the conversation must understand the product in one minute.

Do not draw production before the idea is approved. Three levels, each adding one layer:

| Level | Step | Adds | Domain cap |
|---|---|---|---|
| M0 — the idea | 1 | actors, actions, records, fields, questions | 5 |
| M1 — the product | 2 | constraints, out of scope, artifacts | 9 |
| M2 — production | 6 | services, layers, cost, failure plan | 12 |

The cap comes from working memory, not taste: a central capacity limit of about four chunks
(Cowan, 2001, *Behavioral and Brain Sciences* 24:87–185) means a legend of seven shapes plus six
arrow types is already more than a non-technical reader holds at once. Four shapes fit inside that
limit with room for the labels.

## The vocabulary

Four classes. Every node row belongs to exactly one; constraints, fields and non-goals are not
nodes.

| Class | Shape | Mermaid | Answers | It is not |
|---|---|---|---|---|
| Actor | stadium | `([Customer])` | who acts, as a role | a person; one person can hold two roles |
| Action | flag | `>Book]` | what changes, from which state to which | a feature, a screen or a button |
| Record | rectangle | `[Booking]` | what the product keeps and must remember | a database table; fields are cells in its row |
| Service | subroutine | `[[App]]` | what runs it, at what cost, when it fails | a product feature; M2 only |

Everything a first draft wants to draw as a seventh shape is a property or a constraint. Put it
where it belongs:

| Tempting node | Where it lives | Why it is not a node |
|---|---|---|
| Field, column, attribute | the `fields` cell of its Record | an attribute has no identity apart from the record |
| Money, price, plan | `cost`, `period`, `source`, `checked_on` of a Service | a quantity with a unit and a date is not an entity |
| Rule, policy, validation | a `## Constraints` row with `applies_to` | a norm is not an object; it constrains one |
| Status, state | the `states` cell of a Record | a position in a lifecycle, not a second record |
| Non-goal | a `## Out of scope` row | absence is not a node |
| Person, account, user | a `role_of` value on an Actor | identity and role are different; a barber can be a customer |

This is the whole correction to the usual diagram: money, rules and fields stop being boxes, so
the picture stops lying about what the product contains.

## Relations are columns

There are five slots, and nothing else. Three relate rows to rows: does, changes, guards. Two
attach a fixed value to a service: layer, cost. Each is a column, so it cannot be ambiguous, and
the script checks it. The picture's arrows express only these slots; anything else is decoration
and gets deleted.

| Slot | Column | Domain → range | Cardinality |
|---|---|---|---|
| does | `Actions.actor` | Actor → Action | exactly one actor per action |
| changes | `Actions.object` | Action → Record | exactly one record per action |
| guards | `Constraints.applies_to` | Constraint → Action or Record | zero or more per node |
| runs in | `Services.layer` | Service → layer | exactly one layer per service |
| costs | `Services.cost/period/source/checked_on` | Service → money | exactly one price per service |

Two consequences worth stating. First, there is no direct Actor-to-Record edge: the action is what
carries the change, so a reader can always answer "who did what to which record". Second, a rule is
never an arrow between two records; it attaches to the node it guards.

## M0 — the idea

The whole file, three to five domain rows. The founder's nouns, no technology. Copy this shape:

```markdown
# System map — barber booking

Level: M0
Updated: 2026-12-11

## Actors
| id | label | role_of | artifact |
|---|---|---|---|
| A-customer | Customer | person | - |
| A-barber | Barber | person | - |

## Records
| id | label | fields | states | artifact |
|---|---|---|---|---|
| R-booking | Booking | time:not-personal, service:not-personal | requested, confirmed | - |

## Actions
| id | label | actor | object | before | after | artifact |
|---|---|---|---|---|---|---|
| X-book | books | A-customer | R-booking | no booking at that time | requested | - |
| X-confirm | confirms | A-barber | R-booking | requested | confirmed | - |

## Competency questions
| # | question | answer |
|---|---|---|
| 1 | Who can do each action? | A-customer books, A-barber confirms |
| 2 | What does each action change? | R-booking |
| 3 | What must never happen? | not decided yet, step 2 |
| 4 | Which fields are personal? | none yet |
| 5 | What runs it, and what does it cost? | not decided yet, step 6 |
| 6 | What happens when it is down? | not decided yet, step 6 |
| 7 | What is out of scope? | not decided yet, step 2 |
```

Every field ends in `:personal` or `:not-personal`. That flag is not paperwork: a `personal` field
is the trigger for the step-10 legal decision, so it is cheaper to mark it at step 1 than to
discover it at launch.

The `before` and `after` columns are the smallest useful model of time. They stop the map from
being a snapshot: every action says which state it leaves, which is what the step-2 acceptance
criteria need.

## M1 — the product

Set `Level: M1`. Add the constraints and the non-goals, and fill the `artifact` column. Nothing
else changes.

```markdown
## Constraints
| id | kind | statement | applies_to | artifact |
|---|---|---|---|---|
| C-no-double | never | two confirmed bookings at the same time | R-booking | docs/2-behavior/behaviors.md#B1 |
| C-cancel-own | requires | only the customer who booked may cancel | X-cancel | docs/2-behavior/behaviors.md#B3 |

## Out of scope
| item | why |
|---|---|
| online payment | v1 takes payment in the shop |
```

`kind` is one of three, and the choice matters later:

- `never` — an invariant; becomes a database constraint or a check at step 3.
- `requires` — a precondition; becomes an acceptance criterion at step 2.
- `transition` — a legal move between states; becomes a test at step 7.

A constraint without a kind is a wish. The checker rejects it.

## M2 — production

Set `Level: M2`, at step 6, after the product map is agreed. Add services. Each one carries its
layer, its real price with a source and a date, and its failure plan.

```markdown
## Services
| id | label | layer | cost | period | source | checked_on | failure | artifact |
|---|---|---|---|---|---|---|---|---|
| S-app | Hosted app | runtime | 0 | month | https://vercel.com/pricing | 2026-12-11 | site down until the next deploy | docs/6-deploy/plan.md#app |
| S-db | Database | data | 0 | month | https://neon.com/pricing | 2026-12-11 | bookings stop; restore from backup | docs/6-deploy/plan.md#db |
```

Layers follow the container idea from the C4 model: `runtime` runs the product, `data` stores it,
`delivery` sends mail or messages, `infra` hosts the rest. The tag is what keeps booking and
database from sitting in the same undifferentiated row of boxes.

Two hard rules at this level. A price is never "free" or "cheap": it is a number, a period, a URL
and the date it was checked. And a service with no failure plan is not production yet, because the
founder has not answered what happens when it breaks.

## The ML pack

Only when the product predicts, classifies or recommends. It adds no new shapes — it reuses them,
which is the test that the four classes were the right cut:

| Row | Value | Source | Checked on |
|---|---|---|---|
| dataset | which Record, where it comes from, how many rows | https://... | 2026-12-11 |
| labels | who labels, how a sample is checked | - | 2026-12-11 |
| metric | one number and the threshold that counts as working | https://... | 2026-12-11 |
| review | who sees a prediction before it acts | - | 2026-12-11 |
| drift | what is monitored, how often, what triggers a retrain | https://... | 2026-12-11 |

A dataset is a Record, training is an Action, the model is a Service, a prediction is a Record.
Three constraints apply and are not optional: no training on a `personal` field without a recorded
consent line; every prediction is reviewable by a named role; the metric is measured before launch,
not claimed after it. An ML system without those three is a demo, whatever the accuracy.

## Competency questions

These seven are the test. If the map cannot answer one, the map is incomplete; add a row or record
the gap explicitly. They are also the instrument for the evaluation below, so they must stay fixed
across products.

| # | Question | What a good answer proves |
|---|---|---|
| 1 | Who can do each action? | every actor has a role and at least one action |
| 2 | What does each action change? | every action names one record and its states |
| 3 | What must never happen? | at least one invariant exists, typed |
| 4 | Which fields are personal? | the legal trigger is visible, not buried |
| 5 | What runs it, and what does it cost? | every service has a price, a source and a date |
| 6 | What happens when it is down? | production has a failure plan |
| 7 | What is out of scope? | the boundary is stated, not implied |

A question that no row can answer is a finding, not a failure of the model. Write it down and move;
silence is what turns a map into decoration.

## How the founder corrects it

1. **Show the smallest map.** M0, three to five rows.
2. **Ask one question.** "Which row is wrong, missing, or should not be there?" Point at rows, not
   at the picture.
3. **Change only that row.** Show the redraw in one line: "Added `cancel`; removed `payment`."
4. **Record the correction.** The changed row is a line in `brief.md` or a non-goal. The map is not
   a second spec.
5. **Probe once.** Plant two wrong rows — an actor who cannot act, a record nobody writes — and ask
   which are wrong. Agreement is cheap; finding an error is evidence.

If the founder says "I don't know", take the default from the brief, write the row, and say it is
an assumption. They can point at it later. If they say "looks fine" twice, stop asking and run the
probe; a map nobody can fault is usually a map nobody read.

## Where each row lands

Every row must become a line in a real artifact, or be deleted. This table is the reason the map
is not a second specification.

| Row | Becomes | Step |
|---|---|---|
| Actor | a role in the visibility matrix | 5 |
| Action | a behavior `B#` with acceptance criteria | 2 |
| Record | a table in the ERD | 3 |
| Field marked `personal` | a privacy decision and a retention rule | 5, 10 |
| Constraint `never` | a database constraint or a guard | 3, 5 |
| Constraint `requires` or `transition` | an acceptance criterion or a test | 2, 7 |
| Service | a line in the deploy plan and the free-tier check | 6 |
| Cost | the budget or the cost ceiling | 1, 10 |

## The check

```bash
scripts/check-map.sh docs/1-idea/system-map.md
```

It proves: ids are unique and prefixed by class; every action resolves to one actor and one record;
every constraint points at a node that exists; every field carries a personal flag; every service
has a number, a period, a source and a date; no actor or record is orphaned; the level cap holds;
no technology word appears in the product layer.

It cannot prove meaning. It cannot tell whether `Booking` is the right record, whether the price is
still true, or whether the founder understood the picture. Those need the seven questions and a
person. A clean check is the floor, not the verdict.

Why tables and not YAML: one artifact that the founder and the script both read. Two files drift;
one does not. The picture is generated from the tables, never edited by hand.

## Evidence

No result yet. This is the protocol, and until it is run the kit must not claim the map works.

- **Design.** 3 conditions — prose brief only, map only, map plus prose — within-subject,
  counterbalanced, N = 12–20 founders who have not seen the product.
- **Primary measure.** Answers to the seven competency questions, scored against the accepted map:
  accuracy and time.
- **Comprehension.** Error detection: two planted faults, does the founder find them? Target 80%.
- **Load and confidence.** NASA-TLX after each condition; confidence per answer scored with a Brier
  score, because a confident wrong answer is the failure that matters.
- **Ablation.** Four shapes versus seven; cap 9 versus no cap. The prediction from Cowan (2001) is
  that seven shapes cost accuracy without buying expressiveness.
- **Coding.** Two coders on the open answers, Cohen's κ reported. Below 0.6, the questions are
  rewritten before the numbers are trusted.

## Rules

- **Three to five rows at M0, nine at M1, twelve at M2.** More means v1 is too big; the rest goes to `backlog.md`.
- **The founder's words.** "Booking", not "reservation entity"; "barber", not "resource owner".
- **Four classes, five columns.** A sixth class needs a written reason in an ADR, not a new shape.
- **The table wins over the picture.** Regenerate the picture when they disagree.
- **The brief and the ERD win over the table.** If the map contradicts them, fix the map.
- **Money has a number, a period, a source and a date.** No cloud shape with "cheap" on it.
- **Personal fields are flagged at step 1.** That flag is the legal trigger at step 10.
- **One file, updated in place.** Steps 1, 2 and 6 edit the same file; the level line says which.
- **No service before step 6.** A draw of production before the product is agreed hides the decision.

## Common failures

| Smell | What it means | Fix |
|---|---|---|
| A dozen rows and a legend longer than the map | the product is not scoped | split v1 and later |
| Boxes named after tables or APIs | technology leaked into the product layer | rename to the founder's words |
| A price written as "free" | a guess will reach the deploy plan | number, period, source, date |
| A rule drawn as a box with two arrows | a norm is being modelled as an object | make it a `Constraints` row |
| Every record has ten fields | data modelling started at step 1 | keep the fields the questions need |
| The map is drawn once and never updated | it becomes a lie by step 3 | update at 2 and 6 |
| The founder cannot find the wrong row | the map is too dense | cut to five rows |
| The check passes and the product is wrong | shape was verified, meaning was not | run the seven questions |
| "It looks right" with no error found | agreement, not comprehension | run the planted-fault probe |
