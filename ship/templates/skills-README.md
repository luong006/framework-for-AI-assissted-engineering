# Skills

Agent skills for this project: `ship` holds the process, and its stage files live inside it as
`stages/<n>-<name>.md` — they are not separate skills. Anything listed in `lock.md` is vendored,
third-party code.

## Checklist for a vendored skill

1. Always-on? Prefer the host's plugin install over copying files.
2. Copy only the skill directory, never the whole repository.
3. Pin a tag or commit. Never a moving branch.
4. Permissive license only (MIT, Apache-2.0, BSD); record it.
5. Read it first. If it tells the agent to skip validation, tests or approval, do not install.
6. Record it in `lock.md`: source, pin, license, date, reason.
7. Keep the total under eight. Every skill adds a description to every session, paid in
   tokens.

## Never

- Never paste a third-party ruleset into `AGENTS.md`; it overwrites the project map (R26).
- Never let a vendored skill override the approval, honesty or secret rules (R21).
- Never edit a vendored skill in place: fork it, or record the patch in `lock.md`.
