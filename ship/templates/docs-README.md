# Docs

Step folders are numbered by step. Shared folders (`adr/`, `research/`) hold notes that span
steps.

## Contract

| Folder | Step | Holds |
|---|---|---|
| `0-intake/` | 0 | accounts, access, who approved what |
| `1-idea/` | 1 | brief, brand rules, non-goals, optional `system-map.md` (four classes in tables) |
| `2-behavior/` | 2 | testable behaviors, acceptance criteria |
| `3-erd/` | 3 | the ERD and its diagrams, or the one-line no-data note |
| `5-safety/` | 5 | architecture, who sees which data |
| `6-deploy/` | 6 | slice plan, platform choice |
| `7-slices/` | 7-8 | one file per shipped slice, with its preview URL |
| `9-ops/` | 9 | runbook, rollback, backups |
| `10-prelaunch/` | 10 | readiness, with cost, measurement and legal sections only when they apply |
| `11-launch/` | 11 | launch checklist, reviews, owner manual |
| `adr/` | any | one decision per file, never deleted |
| `research/` | any | dated notes with source URLs |

Steps 4 and 7-8 produce code, so they live in `db/` and `app/`; step 7-8 owns both places.

## Naming

- Time-ordered files start with the date: `research/2026-12-11-neon-limits.md`.
- ADRs: `ADR-00x-<topic>.md`, superseded never renumbered.
- Slices: `slice-<NN>-<slug>.md`, matching `6-deploy/plan.md`.

Anything that fits no folder goes to `backlog.md` or `adr/`. Ask before inventing a folder.
