# 03: end-to-end convention walkthrough

**What to build:** confidence that the whole path works together: a scratch repo
runs setup, records a non-default convention, and a grill-me session respects it
end to end, with every scenario from the spec exercised against the edited
skills.

**Blocked by:** 01 (domain-modeling follows the recorded convention), 02 (setup
and grill-me stop hardcoding paths).

**Status:** done

- [x] Scenario 1: no convention file — interview proceeds, no writes, user
      pointed at setup
- [x] Scenario 2: convention with non-default locations — writes land there, not
      at defaults
- [x] Scenario 3: convention file exists but locations missing — suspended
      writes with the distinct "add them" message; no silent fallback
- [x] Scenario 4: convention specifies a format — convention wins; silence —
      built-in format files
- [x] Scenario 5: existing artifacts under a stale layout — no relocation;
      reconciliation deferred to setup
- [x] Scenario 6: grill-me delegates location resolution; the agent-skills block
      is path-free
- [x] `rumdl` clean on every file touched by 01 and 02

## Comments

Walkthrough run against the edited skills (commits `039a4ac`, `3e850cd`,
`321016d`) in a scratch repo at `/tmp/walkthrough`, one sub-repo per scenario:

1. `s1` — no `docs/agents/domain.md`: session ended with zero files written;
   skill text directs the user to run setup. PASS
2. `s2` — convention at `docs/domain/`: glossary and first ADR (directory
   created lazily) landed under `docs/domain/`; root `GLOSSARY.md` and
   `docs/adr/` never created. PASS
3. `s3` — convention file present but location-less: no writes anywhere; skill
   mandates the distinct "locations need to be added" message, no fallback. PASS
4. `s4-convention` / `s4-silent` — format recorded in the convention is the
   authority; with a location-only convention the built-in `GLOSSARY-FORMAT.md`
   / `ADR-FORMAT.md` exist in the skill dir as fallback. PASS
5. `s5` — stale `GLOSSARY.md` + `docs/adr/` left untouched while new writes went
   to the convention location; setup's explore step flags conflicts for
   reconciliation with the user. PASS
6. Read: `grill-me/SKILL.md` says "glossary at the location that skill resolves"
   (no path); setup's agent-skills block names only the two convention files.
   PASS
7. `rumdl check` on all six files touched by 01 and 02: no issues. PASS
