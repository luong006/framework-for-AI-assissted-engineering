# System map — barber booking

Level: M2
Updated: 2026-12-11

## Picture

```mermaid
flowchart LR
  C([Customer]) -->|books, cancels| B[Booking]
  O([Barber]) -->|confirms| B
  B -.->|guarded by| R{{No double booking}}
  A[[App]] -.->|reads and writes| DB[(Database)]
  H[[Host]] -.->|runs| A
```

## Actors

| id | label | role_of | artifact |
|---|---|---|---|
| A-customer | Customer | person | docs/5-safety/visibility.md#customer |
| A-barber | Barber | person | docs/5-safety/visibility.md#barber |

## Records

| id | label | fields | states | artifact |
|---|---|---|---|---|
| R-booking | Booking | name:personal, phone:personal, time:not-personal, service:not-personal | requested, confirmed, cancelled | docs/3-erd/erd.md#bookings |

## Actions

| id | label | actor | object | before | after | artifact |
|---|---|---|---|---|---|---|
| X-book | books | A-customer | R-booking | no booking at that time | requested | docs/2-behavior/behaviors.md#B1 |
| X-confirm | confirms | A-barber | R-booking | requested | confirmed | docs/2-behavior/behaviors.md#B2 |
| X-cancel | cancels | A-customer | R-booking | requested or confirmed | cancelled | docs/2-behavior/behaviors.md#B3 |

## Constraints

| id | kind | statement | applies_to | artifact |
|---|---|---|---|---|
| C-no-double | never | two confirmed bookings at the same time | R-booking | docs/2-behavior/behaviors.md#B1 |
| C-cancel-own | requires | only the customer who booked may cancel | X-cancel | docs/2-behavior/behaviors.md#B3 |

## Out of scope

| item | why |
|---|---|
| online payment | v1 takes payment in the shop |

## Services

| id | label | layer | cost | period | source | checked_on | failure | artifact |
|---|---|---|---|---|---|---|---|---|
| S-app | Hosted app | runtime | free | month | https://vercel.com/pricing | 2026-12-11 | site down until the next deploy | docs/6-deploy/plan.md#app |
| S-db | Database | data | 0 | month | https://neon.com/pricing | 2026-12-11 | bookings stop; restore from backup | docs/6-deploy/plan.md#db |

## Competency questions

| # | question | answer |
|---|---|---|
| 1 | Who can do each action? | A-customer and A-barber |
| 2 | What does each action change? | R-booking |
| 3 | What must never happen? | C-no-double |
| 4 | Which fields are personal? | name and phone in R-booking |
| 5 | What runs it, and what does it cost? | S-app and S-db, 0 per month |
| 6 | What happens when it is down? | the failure column in Services |
| 7 | What is out of scope? | online payment |
