# 02: setup and grill-me stop hardcoding paths

**What to build:** the conventions are recorded and referenced in exactly one
place. The setup skill's domain-docs template states each location once in a
single "Domain docs" section (replacing the reader-only framing), keeping the
non-location reader behaviours (proceed silently when files are absent, use the
glossary's vocabulary, flag ADR conflicts). The agent-skills block setup writes
into a repo's agent instructions points at the convention files instead of
naming paths. Setup's explore step picks up the duty to flag artifacts written
under a stale layout for reconciliation with the user. The grill-me skill's
domain-modeling step delegates glossary resolution to the domain-modeling skill
instead of naming a path.

**Blocked by:** None (can start immediately).

**Status:** done

- [x] Running setup in a fresh scratch repo produces a convention file with one
      "Domain docs" section stating glossary and ADR locations once
- [x] The agent-skills block names no glossary/ADR paths and points at the
      convention files
- [x] Setup's explore step surfaces existing artifacts that conflict with the
      convention being recorded
- [x] grill-me's domain-modeling step contains no hardcoded glossary path and
      defers resolution to domain-modeling
- [x] `rumdl` clean on the edited skills and templates

## Comments

- Restructured `setup/templates/domain.md`: a single "Domain docs" section
  states each location once, replacing the reader-only "before exploring"
  framing; kept proceed-silently, vocabulary, and ADR-conflict behaviours.
  Rewrote the agent-skills block in `setup/SKILL.md` to point at the two
  convention files ("follow those files; don't assume defaults") with no
  glossary/ADR paths. Extended setup's explore step to flag artifacts at
  conflicting paths for reconciliation with the user (never move silently),
  echoed in the present-findings step. Changed grill-me's domain-modeling step
  to challenge terms "against the glossary at the location that skill resolves".
  Verified via a fresh scratch-repo setup walkthrough (incl. a stale-layout
  artifact) and text checks per the spec's Testing Decisions; `rumdl` clean.
