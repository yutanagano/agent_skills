# 03: end-to-end convention walkthrough

**What to build:** confidence that the whole path works together: a scratch repo
runs setup, records a non-default convention, and a grill-me session respects it
end to end, with every scenario from the spec exercised against the edited
skills.

**Blocked by:** 01 (domain-modeling follows the recorded convention), 02 (setup
and grill-me stop hardcoding paths).

**Status:** ready

- [ ] Scenario 1: no convention file — interview proceeds, no writes, user
      pointed at setup
- [ ] Scenario 2: convention with non-default locations — writes land there, not
      at defaults
- [ ] Scenario 3: convention file exists but locations missing — suspended
      writes with the distinct "add them" message; no silent fallback
- [ ] Scenario 4: convention specifies a format — convention wins; silence —
      built-in format files
- [ ] Scenario 5: existing artifacts under a stale layout — no relocation;
      reconciliation deferred to setup
- [ ] Scenario 6: grill-me delegates location resolution; the agent-skills block
      is path-free
- [ ] `rumdl` clean on every file touched by 01 and 02
