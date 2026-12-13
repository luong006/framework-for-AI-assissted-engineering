---
name: Ship 3 — ERD
description: Step 3 of the pipeline. Draw the data as a crow's-foot ERD a non-technical owner can review, one table per behavior, before any schema exists. Load when STATE.md is at step 3.
---

# Step 3 — ERD draft

The founder cannot read SQL. They can read a picture and point at the wrong box. This step
turns the `Data implied` lines from step 2 into an entity-relationship diagram, so the schema is
reviewed before it is built.

**No-data path.** If no behavior stores anything — a calculator, a landing page, a static guide —
write one line in `docs/3-erd/erd.md` and in `STATE.md`, skip step 4, and do not run
`check-erd.sh`. The normal exit criteria do not apply; the founder reviews that one line. Do not
invent a table to satisfy the pipeline.

## Load when

- `docs/STATE.md` has `step: 3`.
- A later step needs a new column or table. Read this file again, update the ERD in the same
  change, then migrate.

## Inputs

- `docs/2-behavior/prd.md` — `B1…B5`, especially each `Data implied` line.
- `docs/1-idea/brief.md` — the metric and the non-goals, to catch a table that serves neither.
- `docs/1-idea/system-map.md`, when it exists — each `Records` row should become one table; a
  table with no row is scope creep, and a row with no table is a missed requirement.
- `docs/backlog.md` — so a deferred feature is not modelled early.

No code, no schema, no framework. If the project already has a schema, the ERD describes what
exists, not what was hoped for.

## Ask before you build

One round per turn, at most five questions, each with a default. Same two tests: the answer
must change a line of `erd.md`; stop when the next answer would change no line. A second round
only if the first left a table or a relationship open.

In idea-first mode, choose the defaults, draft the artifact, and ask only the two questions that
need the founder; the rounds below are the answers-first script.

### Round 1 — the row, the owner, the end

| # | Question | Default | What it changes |
|---|---|---|---|
| 1 | One row in `<table>` is what, in one sentence? | the noun from the behavior | whether it is an entity or a column |
| 2 | Can one row exist on its own, or only attached to another row? | attached, if it is a line item or a detail | identifying relationship and delete rule |
| 3 | If someone deletes a `<parent>`, what must happen to its `<children>`? | children of an order are deleted with it; a customer is never hard-deleted | `CASCADE`, `RESTRICT` or soft delete |
| 4 | What must you still be able to look up a year from now? | the order, its lines, the price paid | history columns and snapshots |
| 5 | Who may see each row — everyone, its owner, or only you? | its owner, plus you | `owner_id` / `tenant_id` on owned tables |

### Round 2 — edges that change the shape

| # | Question | Default | What it changes |
|---|---|---|---|
| 1 | Can the same `<thing>` belong to two `<containers>` at once? | no | a many-to-many needs a junction table, not a column |
| 2 | Does a name or price change over time, and must an old record keep the old value? | yes for price | a snapshot column on the line, not a lookup to today's price |
| 3 | Do you mark something inactive instead of deleting it? | only for records a person can see | a `status` or `deleted_at`, not both by reflex |
| 4 | What numbers must add up exactly? | money and counts | integer cents, constraints, no floats |
| 5 | What do you expect to add in the first month? | one report, one filter | whether to leave a seam now, never a speculative table |

Hard limit: two rounds. Anything still unknown goes under `## Assumptions` with the default
chosen. Do not ask about indexes, hosting or ORMs; those are step 4.

## The standard this step follows

"ERD standard" here means crow's foot, not a decorative diagram.

| Element | Rule |
|---|---|
| Notation | Mermaid `erDiagram`, crow's foot. One block per domain. Size follows the behaviors and what the founder can still review. |
| Entity name | Lowercase `snake_case`, plural, and it is the real table name: `order_items`. |
| Attribute | Lowercase `snake_case`; type first: `uuid`, `text`, `int`, `boolean`, `timestamptz`. |
| Primary key | `id`, marked `PK`, on every table. |
| Foreign key | `<referenced_entity_singular>_id`, marked `FK`, e.g. `order_id`. |
| Unique | Marked `UK`: an email, a reference, one row per pair. |
| Timestamps | `created_at` and `updated_at` on every table, UTC. |
| Money | Integer minor units, `total_cents`, never a float. |
| Boolean | `is_active`, `has_paid`, `can_edit`. |
| Attributes per table | Only the ones a behavior reads or writes, plus keys, owner and timestamps. Extra columns wait for the migration; the picture is for review, not a full schema. |
| Relationship | Every line has a verb label, read from the first table: `places`, `contains`. |
| Cardinality | Decide minimum (0 or 1) and maximum (1 or many); read both directions aloud. |
| Many-to-many | Never left as a line. Resolve it with a junction table that carries its own facts. |
| Delete rule | Decided per relationship: `CASCADE` for owned children, `RESTRICT` for money and history, soft delete for what a person can see. |
| Derived value | Not stored unless a measured reason exists; a total is summed from its lines. |
| Orphan | A table that answers no behavior is deleted, not kept "for later". |

**Scale is a property of the project.** A directory may need three tables; a booking product
eight; a marketplace fifteen. There is no fixed number. What is fixed: every table serves a
behavior, every attribute is used, and the founder can still answer the six questions without
losing the thread. When the picture stops being reviewable, split it by domain. Never delete a
needed table or a used column to hit a count.

A table is an entity when the noun has its own attributes and lifecycle. If it has neither, it
is a column: `status` is a column, `addresses` is a table when a customer can have two.

**The diagram is logical, the names are physical.** The same name is used in the diagram and in
the migration, so step 4 never has to invent a mapping. Types stay generic on purpose; step 4
chooses the exact type for the chosen database.

## Reading a line aloud

Each relationship is one sentence in each direction. Write both in `erd.md`.

```
customers ||--o{ orders : places
```

- One customer places **zero or many** orders.
- One order is placed by **exactly one** customer.

If either sentence sounds wrong to the founder, the symbols are wrong, even when the picture
looks fine. The symbol at an end describes that end's table, which is the most common reading
mistake.

## Procedure

1. **Collect the nouns.** Take every `Data implied` line and every noun in the behaviors. One
   list, no tables yet.
2. **Promote nouns to tables.** A noun with attributes or a lifecycle becomes a table; the rest
   become columns.
3. **Write "one row is …"** for each table. If the sentence needs an "and", it is two tables or
   a missing junction.
4. **Draw boxes and relationships first, without attributes.** Get the shape right before the
   detail.
5. **Set cardinality by two questions:** at most how many, at least how many. Mark optionality.
6. **Resolve every many-to-many** with a junction table, and give the junction the facts that
   belong to the pairing: `quantity`, `unit_price_cents`, `enrolled_at`.
7. **Add the attributes the behaviors need**, plus keys, owner and timestamps. Every column on
   the picture must be read or written by something; "just in case" waits for the migration.
8. **Normalise by three checks.** No list in one cell; no fact that depends on part of a key; no
   fact that can be derived from another table without a measured reason.
9. **Delete or merge.** Any table that answers no behavior, duplicates another, or exists for a
   feature in the backlog is removed.
10. **Run `scripts/check-erd.sh docs/3-erd/erd.md`.** Fix every finding. It checks the
    mechanical rules; it cannot check meaning.
11. **Review with the founder.** Point at each table and ask the six questions below. Their
    hesitation is a finding.
12. **Cross-check step 2.** Every `B#` and every role named there needs a table, a column or a
    written decision. The table below is the check; a gap sends you back to `prd.md` or back to
    the diagram, not forward.
13. **Write the decisions.** Naming, money, time, delete rules, ownership, and what is not
    modelled yet. A decision that lives only in the conversation is lost.
14. **Stop at the gate.** Show the diagram, ask for one confirmation, then write the approval
    line into `erd.md` and `STATE.md`. Without it, step 4 does not open.

## The six review questions

Ask them in this order, one table at a time. A non-technical owner can answer all six.

1. **"One row here is what?"** — cannot answer: it is not an entity.
2. **"Can this row exist without the row it points to?"** — sets optionality.
3. **"When the parent is deleted, what happens to this?"** — sets the delete rule.
4. **"Is this fact stored anywhere else?"** — finds duplication and drift.
5. **"Which behavior breaks if this table disappears?"** — finds an orphan.
6. **"Is this here because we might need it later?"** — delete it.

Then read every relationship aloud in both directions, as above.

## Cross-check with step 2

Step 2 says who does what; step 3 must say which data holds it. Before closing, fill this in for
every behavior and every role in `prd.md`:

| Question | Passes when | If missing |
|---|---|---|
| Does every `B#` have at least one table, or a line saying it stores nothing? | the "One row is" table cites the right `B#` | go back to step 2 or add the table |
| Does every role (Guest, User, Admin, or the product's own roles) have somewhere to be enforced? | an owner column, a role column, or a written decision saying why none is needed | add the column/table, or record the decision under `## Decisions` |
| Does every refused behavior have data to refuse on? | a status, an owner or a constraint | add it before closing |
| Does a read-only role have a read path that does not expose other people's rows? | `owner_id`/`tenant_id` on the table it reads | add the column; do not leave step 5 to guess |

A single-role product still fills the table: write `one role`, and say why there is no
`owner_id`. A role with no line is a role step 5 will have to invent.

## The hard stop

This is a **hard gate** in the pipeline, level with deploying and spending money. The reason:
once the schema is built, changing it costs more than changing the picture; an extra table at
step 4 is a migration and a run against real data.

1. **Show it.** One screen: the Mermaid diagram, the "one row is" table, and the cross-check. Do
   not paste the whole file into chat.
2. **Ask one question.** "Approve this shape so I can move to the database?" with the default
   `yes`. If the founder corrects it, change the diagram and ask the same question again.
3. **Record the approval.** Add `ERD approved: <name>, <date>` under the `erd.md` title, and
   `erd_approved: <date>` in `STATE.md`.
4. **No answer.** Write `blocked_on_human: waiting for ERD approval` in `STATE.md`, stop the step,
   and do not open step 4. Silence is not approval.
5. **The agent never self-approves.** With no approval line, `STATE.md` stays at step 3 even when
   `check-erd.sh` is clean and every question is answered.

Step 4 checks this line before doing anything; if it is missing, stop and come back here.

## Output shape

`docs/3-erd/erd.md`:

````markdown
# ERD

ERD approved: <name>, <date>. Covers: B1, B2, B3. Tables: 4.

```mermaid
erDiagram
    customers ||--o{ orders : places
    orders ||--|{ order_items : contains
    products ||--o{ order_items : "appears in"

    customers {
        uuid id PK
        text email UK
        text name
        timestamptz created_at
    }
    orders {
        uuid id PK
        uuid customer_id FK
        text status
        timestamptz placed_at
        timestamptz created_at
    }
    order_items {
        uuid id PK
        uuid order_id FK
        uuid product_id FK
        int quantity
        int unit_price_cents
        timestamptz created_at
    }
    products {
        uuid id PK
        text name
        int price_cents
        boolean is_active
        timestamptz created_at
    }
```

## One row is

| Table | One row is | Serves | Key fields | On delete |
|---|---|---|---|---|
| `customers` | one person who can order | B1 | `id`, `email` | never hard-deleted |
| `orders` | one purchase at one moment | B1, B3 | `id`, `customer_id`, `status` | soft delete |
| `order_items` | one product line in one order | B1, B2 | `order_id`, `product_id`, `quantity`, `unit_price_cents` | cascade with the order |
| `products` | one thing for sale | B1 | `id`, `price_cents`, `is_active` | restrict while referenced |

## Relationships read aloud

- One customer places zero or many orders; one order is placed by exactly one customer.
- One order contains one or many order items; one order item belongs to exactly one order.
- One product appears in zero or many order items; one order item names exactly one product.

## Decisions

- Names: snake_case plural, same in the diagram and the migration.
- Money: integer cents; the line stores `unit_price_cents` at the time of purchase.
- Time: `timestamptz`, stored UTC.
- Delete: order items cascade; orders are soft-deleted; a product in use is restricted.
- Ownership: `customer_id` on orders; the admin reads all, a customer reads their own.
- Not stored: order total, summed from its lines; no total column.

## Not modelled yet

- Discounts (backlog: after ten paid orders).
- Addresses (one address is enough for v1; a second address is a new table).

## Assumptions

- One currency, one region.
- A product price may change; old orders keep the price they paid.
````

Rules of the file:

- The diagram is the first thing a person sees; the tables below explain it in their language.
- `Serves` cites behavior ids. A table with no `B` is deleted.
- `Not modelled yet` is explicit, so a deferred feature does not quietly become a table.
- Update the `Covers` line whenever a behavior is added or removed.

## Exit criteria

- [ ] Every table was reviewed in one sitting; if not, the diagram was split by domain.
- [ ] Every table cites at least one behavior, and every behavior's `Data implied` is either
      present or explicitly deferred with a reason.
- [ ] Every table has `id PK`, `created_at`, and a one-line "one row is".
- [ ] Every foreign key is named `<singular>_id`, marked `FK`, and points at an existing table.
- [ ] No many-to-many line remains; each has a junction table with its own facts.
- [ ] Every relationship has a verb label, and both directions were read aloud.
- [ ] Delete rules, money format, time format and ownership are written under `## Decisions`.
- [ ] `scripts/check-erd.sh` reports no findings.
- [ ] The six questions were answered for every table — by the founder where they can, by the
      agent with evidence otherwise; every agent answer is under `## Assumptions`.
- [ ] The step-2 cross-check is filled in: every `B#` has a table or stores nothing, and every
      role has a column or a decision.
- [ ] `ERD approved: <name>, <date>` is in `erd.md`, and `erd_approved` is in `STATE.md`.
- [ ] No table exists for a backlog feature.

## Hand off

- Next: step 4, `stages/4-database.md`, **only after the approval line exists**. The ERD is the
  source of the first migration; if the migration needs a different shape, change the ERD, get it
  approved again, then migrate.
- Step 5 uses the ownership columns (`owner_id`, `tenant_id`, `customer_id`) to write the
  data-visibility matrix. A table without an owner column is either public or a bug.
- A later feature starts at step 2, not here: behavior → data implied → ERD diff → migration.
  Never add a column because a screen wants one.

## Common failures

| Smell | What it means | Fix |
|---|---|---|
| One table per screen | the model follows the UI | model the noun and its lifecycle |
| A `status` and a `deleted_at` and an `is_active` | three ways to say the same thing | one state, one column, or a documented pair |
| `address1`, `address2`, `address3` | a list in disguise | an `addresses` table |
| A many-to-many line | it cannot become a column | a junction table with its facts |
| `product_price` used for old orders | history rewrites itself on a price change | `unit_price_cents` on the line |
| A stored `total_cents` with no reason | it drifts from the lines | derive it, or write the measured reason |
| `float` for money | rounding errors in an invoice | integer cents |
| Cascade on everything | deleting a customer wipes the books | restrict money and history |
| A table "for later" | unbuilt feature, built | delete it; the backlog holds the idea |
| A picture too large to review | the founder stops reading | split by domain until each picture is reviewable |
| A relationship without a verb | the picture is a pile of boxes | label it and read it aloud |
| Types mixed as `string`, `String`, `VARCHAR` | no decision was made | one generic type per column on the diagram |
| "The picture looks fine, let's do the database" | step 4 runs on a shape nobody approved | stop at the gate, ask for one confirmation, record the approval |
| A role in the PRD with no column on the ERD | step 5 will invent permissions | add an owner/role column or write the one-role decision |
| A new behavior adds a table but `Covers` is unchanged | diagram and PRD drift apart | update `Covers` and the cross-check in the same turn |
