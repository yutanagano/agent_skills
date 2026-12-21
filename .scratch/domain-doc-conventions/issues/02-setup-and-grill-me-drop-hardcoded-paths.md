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

**Status:** ready

- [ ] Running setup in a fresh scratch repo produces a convention file with one
      "Domain docs" section stating glossary and ADR locations once
- [ ] The agent-skills block names no glossary/ADR paths and points at the
      convention files
- [ ] Setup's explore step surfaces existing artifacts that conflict with the
      convention being recorded
- [ ] grill-me's domain-modeling step contains no hardcoded glossary path and
      defers resolution to domain-modeling
- [ ] `rumdl` clean on the edited skills and templates
