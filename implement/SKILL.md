---
name: implement
description: "Implement a ticket: drive tdd at the spec's pre-agreed seams, then close out with code-review before committing."
disable-model-invocation: true
---

# Implement

Implement the work described by a ticket, and its spec if there is one.

The issue tracker conventions should have been provided to you: read
`docs/agents/issue-tracker.md` if it exists. If it doesn't, tell the user to run
`/skill:setup` first.

## Process

1. Fetch the ticket. If the user passes a ticket reference, fetch it (and its
   spec, if any) per `docs/agents/issue-tracker.md` and state its title before
   starting. If the reference is ambiguous, ask.

2. Load and follow the `tdd` skill to build the ticket, at the pre-agreed seams:
   the ones the spec's Testing Decisions section records. If the spec names no
   seams, agree them with the user before writing any test.

3. Run typechecking regularly and single test files regularly, and the full test
   suite once at the end.

4. Once done, commit your work to the current branch.

5. Load and follow the `code-review` skill to review all commits made in this
   session, with the ticket (and its spec) as the spec source. Commit any fixes
   on top. This reviews your own work in your own context, so offer the user a
   cold read instead: tell them to run `/new`, then ask for a code review since
   the session's base commit (name the commit or ref yourself).

## Context hygiene

Run one ticket per fresh session: `/new`, then `/skill:implement <ticket>`. The
grilling, spec, and tickets (`grill-me` → `to-spec` → `to-tickets`) should all
happen in one unbroken session before the first implement; each implement run
needs only its ticket and its spec, so the last one's context is disposable.
