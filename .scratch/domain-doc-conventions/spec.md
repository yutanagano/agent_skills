# Spec: domain docs follow the recorded convention

## Problem Statement

When a user works in a repository that has not run the setup skill, the
domain-modeling skill writes the glossary and ADRs at its hardcoded default
locations (repo-root glossary, root-level ADR directory). If the user later runs
setup and records a different convention, the repository ends up with artifacts
written under the default layout while the recorded convention says something
else — two conflicting conventions coexisting silently. The same drift affects
the grill-me session, which challenges terms against the hardcoded default
glossary path, and the agent-skills block that setup writes into the repo's
agent instructions, which hardcodes the default paths.

## Solution

The recorded convention becomes the single source of truth for where domain docs
live, and the domain-modeling skill checks it before every domain-doc write. If
no convention is recorded, domain-modeling keeps interviewing but suspends
glossary/ADR writes and points the user at setup — the convention itself is
never lazy, only the files are. The setup skill stops hardcoding paths in the
agent-instructions block, and its domain-docs template is simplified to state
locations once for both reading and writing.

## User Stories

1. As a repository owner, I want domain-modeling to write the glossary and ADRs
   wherever my recorded convention says, so that my repo has exactly one
   convention and no stale duplicates.
2. As a repository owner who has not run setup, I want the grilling session to
   continue even though domain-doc writes are suspended, so that a missing
   config file never blocks the conversation I invoked the session for.
3. As a repository owner who has not run setup, I want to be told to run the
   setup skill when domain-modeling wants to write domain docs, so that I know
   how to enable recording.
4. As a repository owner with a non-default convention, I want the convention
   consulted on every run — not just when files are first created — so that
   pre-existing artifacts don't override my recorded convention.
5. As a repository owner whose convention specifies a custom glossary or ADR
   format, I want my recorded format to win over the skill's built-in format
   files, so that my docs match my team's expectations.
6. As a repository owner whose convention is silent about format, I want the
   skill's built-in format files to apply, so that I still get useful structure
   without specifying it.
7. As a repository owner with artifacts written under the old default layout
   after a later convention change, I want setup — not domain-modeling — to
   reconcile them, so that file moves happen with my explicit involvement.
8. As a repository owner who hand-edited the convention file incompletely, I
   want a distinct message telling me the locations are missing, rather than a
   silent fallback to defaults, so that I can fix the file instead of
   discovering drift later.
9. As a user of the grill-me skill, I want glossary location resolution
   delegated to domain-modeling rather than hardcoded in the skill text, so that
   the convention is owned in exactly one place.
10. As an agent reading a repo's agent instructions, I want the agent-skills
    block to point at the convention files instead of naming paths, so that
    editing the convention file never leaves a stale block behind.
11. As a maintainer of the skills suite, I want the domain-docs convention
    template to state each location once, so that read-side and write-side
    guidance cannot disagree.
12. As a maintainer of the skills suite, I want every edited markdown file to
    pass the repo's linter, so that the suite keeps its formatting standard.

## Implementation Decisions

- The convention check lives in the domain-modeling skill only. All other skills
  that need domain-doc locations resolve them through that skill's rules.
  (Decision DRY: one owner per fact.)
- The convention file recorded by setup is the single source of truth for
  glossary and ADR locations. It is authoritative on every run, including when
  files already exist at other paths.
- When the convention file does not exist, or exists but does not record the
  locations, domain-modeling suspends glossary/ADR writes for the session but
  continues the interview and all discussion. It tells the user to run the setup
  skill, distinguishing "no convention file — run setup" from "convention file
  exists but doesn't record locations — add them". Never a silent fallback to
  defaults.
- A recorded convention overrides location and format. The skill's built-in
  glossary and ADR format files act as fallback when the convention is silent.
- domain-modeling never relocates existing artifacts. Reconciliation of
  artifacts written under a stale layout is the setup skill's responsibility,
  folded into its explore step which already looks for existing conventions.
- The grill-me skill's domain-modeling step delegates glossary resolution to the
  domain-modeling skill instead of naming a path.
- The setup skill's agent-skills block stops hardcoding paths and instead points
  at the two convention files ("follow those files; don't assume defaults").
- The setup skill's domain-docs template is restructured: a single "Domain docs"
  section states each location once (replacing the reader-only "before
  exploring" framing). Non-location reader behaviours — proceed silently when
  files are absent, use the glossary's vocabulary, flag ADR conflicts — are
  kept.
- Lazy file creation is preserved: the convention is explicit and upfront (via
  setup), the glossary and ADR files themselves are still created lazily when a
  term or decision is resolved.

## Testing Decisions

- Good tests here are behavioural: observe whether skill-driven writes land
  where the recorded convention says, given different convention-file states. No
  unit tests — this repo has no code or test framework, and the "code" is agent
  instructions.
- The single agreed seam: **scenario walkthroughs** — run (or read) the skills
  as the agent would, in a scratch repo with varying convention-file states, and
  check where writes land. No new seams; none exist.
- Scenarios:
  1. No convention file → interview proceeds, no writes, user pointed at setup.
  2. Convention with non-default locations → writes land there, not at defaults.
  3. Convention file exists but locations missing → suspended writes with the
     distinct "add them" message; no silent fallback.
  4. Convention specifies a format → convention wins; silence → built-in format
     files.
  5. Existing artifacts under a stale layout → no relocation; reconciliation
     deferred to setup.
  6. grill-me delegates location resolution; the agent-skills block is path-free
     (verified by reading the skill text).
- Prior art: the repo's linter (rumdl) is the existing check for every edited
  markdown file; no other automated tests exist.

## Out of Scope

- Read-side consumers of domain docs (the spec, ticket, review, and implement
  skills) continuing to locate the glossary/ADRs by default path. The agreed bug
  is a write conflict; read-side drift is a separate, smaller problem worth a
  follow-up.
- Migration tooling beyond mentioning reconciliation in setup's explore step.
- Any change to the grilling skill itself.

## Further Notes

The design was settled in a grill-me session: convention check in
domain-modeling, setup as the explicit upfront step, migration as setup's job,
format precedence convention-over-skill. This repo dogfoods the new convention:
its own recorded convention file and agent-skills block were written under the
redesigned rules during the setup run that preceded this spec.
