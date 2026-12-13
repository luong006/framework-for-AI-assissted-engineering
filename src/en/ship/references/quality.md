# Quality

Quality is not a phase at the end. It is the price of a slice: the slice is finished when
something proves it. Speed is bought by shipping fewer slices, never by weakening the check.

## What counts as evidence

| Evidence | Counts | Does not count |
|---|---|---|
| A command and its real output | yes, paste it | "the tests pass" |
| A deployed URL answering, with the status | yes | "it should work now" |
| A manual walk with what was clicked and seen | yes, in the slice note | "I checked it" |
| A screenshot of a green dashboard | only with the command and output | a green check mark alone |
| The agent's summary | never | — |

If you cannot produce the output, you have not verified anything. Say so.

## Reading a change

Review in this order, because a later item cannot rescue an earlier one: **correct, safe, holds
under load, tested, fast, lean.**

- Read the diff, then the code it touches: callers of every changed function, the functions it
  calls, the tests, the README. A change can break code it never edits; when a signature, return
  value or behavior changes, grep every caller.
- Judge load against what the repo actually does — one person running a script, or many users at
  once — and say which load you assumed.
- A finding needs a concrete case: this input or situation leads to this wrong result. No case,
  no finding.
- Report in three groups: **must fix** (a bug, a security hole, data loss, breaks at the expected
  load), **should fix** (risky code without a test, real slowness, duplication), **nice to have**
  (small speed-ups, shorter forms). Number the findings so the founder can say "fix 2 and 5".
- Each finding has four short parts: what this is, the problem, the smallest fix, and what
  happens if we skip it.
- A `shortcut:` marker that names its ceiling is a decision, not a finding — unless the expected
  load already crosses that ceiling.

## What to test, and at which level

| Level | Covers | Required when |
|---|---|---|
| Smoke | app answers, home page renders, one write reads back | step 6 and every slice |
| Rule test | a branch in a business rule: slot availability, hold expiry, double booking, permission | the behavior has two or more outcomes |
| End to end | sign-in, payment, deleting data, anything irreversible | once per risky path, before launch |

No coverage percentage is a target. A small suite that exercises the real path beats a large
suite that mocks it.

## Evidence floor for a slice

The full code checklist is in `craft.md`; this is the minimum proof that it happened.
A slice is done when all six are true:

1. Every acceptance line of the slice was observed, not assumed.
2. Build passes, tests pass, and the output is pasted.
3. The previous slices still pass.
4. No secret is in the diff.
5. Production is healthy after merge.
6. The slice note in `docs/7-slices/` names the URL and the command used.

## The three-attempt budget

One attempt = one change to code, configuration, dependencies or generated artifacts. Reading
files and probing are free.

Before the first edit, write down the **fingerprint**: the command, the error class, and the
assertion that fails. Not the message text, which changes with every patch, and not the patch
hash, which makes every edit look like progress.

- Same fingerprint twice = no progress. Stop patching.
- Three attempts without a new observation = the budget is spent.
- A new session, a new model, or a renamed hypothesis does not reset the budget.

## Root cause, when attempts run out

Do not try a fourth variation of the same idea. Run this sequence:

1. List each mechanism you tried, and the observation that ruled it out.
2. Name the boundary you have **not** observed yet: input, dispatch, configuration,
   dependency, generated artifact, process, storage, network, or presentation.
3. Take one new observation at that boundary: a log line, a trace, a minimal probe.
4. Write a hypothesis that predicts a **different** observation.
5. Continue only if that observation can tell the two apart. Otherwise report blocked.

## Escalating to the founder

A report a non-technical founder can act on has five parts:

```
Claim: what was supposed to work
Command: what was run
Output: the real text, trimmed
Ruled out: two hypotheses, each with the observation that killed it
Need: the one thing only you can give — a decision, an access, a piece of data
```

"Still working on it" after three attempts is not a status. "Blocked on X" is.

## Session hygiene

After two corrections on the same issue, the conversation is full of failed approaches and the
agent starts reusing them. Save what was learned to `docs/PROGRESS.md`, start a fresh session,
and restate the problem with the evidence. A clean context plus good evidence beats a long
context plus hope.

## Never

- Never weaken an assertion to pass (R30).
- Never mock the boundary that is failing; it removes the only thing being tested.
- Never delete or skip a failing test without writing why, in the same commit.
- Never change the expected output to match the observed bug. Update one only when a written
  decision changed the behaviour first, and name it (R30).
- Never call a flaky test "fine". Mark it, investigate it, or remove it with a reason.
