# System map — barber booking

Level: M0
Updated: 2026-12-11

## Actors

| id | label | role_of | artifact |
|---|---|---|---|
| A-customer | Customer | person | - |

## Records

| id | label | fields | states | artifact |
|---|---|---|---|---|
| R-booking | Booking | time:not-personal, service:not-personal | requested | - |
| R-payment | Payment | amount:not-personal | - | - |

## Actions

| id | label | actor | object | before | after | artifact |
|---|---|---|---|---|---|---|
| X-book | books | A-customer | R-booking | no booking at that time | requested | - |

## Competency questions

| # | question | answer |
|---|---|---|
| 1 | Who can do each action? | A-customer |
| 2 | What does each action change? | R-booking |
| 3 | What must never happen? | not decided yet, step 2 |
| 4 | Which fields are personal? | none yet |
| 5 | What runs it, and what does it cost? | not decided yet, step 6 |
| 6 | What happens when it is down? | not decided yet, step 6 |
| 7 | What is out of scope? | not decided yet, step 2 |
