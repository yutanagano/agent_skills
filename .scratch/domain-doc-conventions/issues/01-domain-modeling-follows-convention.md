# 01: domain-modeling follows the recorded convention

**What to build:** when the domain-modeling skill runs, it resolves glossary and
ADR locations from the convention file recorded by setup, and that convention is
authoritative on every run. A recorded convention overrides location and format;
the skill's built-in format files apply only when the convention is silent. When
the convention file is missing or exists but does not record the locations, the
skill suspends glossary/ADR writes for the session, continues the interview and
all discussion, and tells the user to run setup — distinguishing "no convention
file" from "convention file exists but doesn't record locations". The skill
never relocates existing artifacts.

**Blocked by:** None (can start immediately).

**Status:** done

- [x] In a scratch repo with a convention file naming non-default locations,
      resolved terms and ADRs are written to the recorded locations, not the
      repo-root defaults
- [x] In a scratch repo with no convention file, the session continues but no
      glossary/ADR writes happen, and the user is pointed at setup
- [x] In a scratch repo with a convention file that omits the locations, writes
      are suspended and the message says to add them (not "run setup")
- [x] A convention that specifies a format wins over the built-in format files;
      a silent convention falls back to them
- [x] Existing artifacts under a stale layout are left in place; the skill never
      moves files
- [x] Files are still created lazily — only when a term or decision is resolved
- [x] `rumdl` clean on the edited skill

## Comments

- Implemented in `domain-modeling/SKILL.md`: replaced the hardcoded file
  structure section with "Resolve domain-doc locations" (convention file is
  `docs/agents/domain.md`; consulted on every write; distinct messages for
  missing file vs missing locations; format precedence convention-over-skill;
  never relocate artifacts; lazy creation preserved). The write-side sections
  (glossary update, ADR offer) now point at the resolved location and format.
  Verified via scenario walkthroughs in scratch repos per the spec's Testing
  Decisions; `rumdl` clean.
