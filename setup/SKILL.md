---
name: setup
description: Configure repo conventions for the skills suite - issue tracker, glossary, and ADR layout. Run once per repo before using the other skills.
disable-model-invocation: true
---

# Setup

Scaffold the per-repo configuration that the other skills assume:

- **Issue tracker**: local markdown files under `.scratch/`
- **Domain docs**: a convention file stating where the glossary and ADRs live

## Process

### 1. Explore

Read whatever exists:

- `AGENTS.md` and `CLAUDE.md` at the repo root: does either exist? Does it
  already have a `## Agent skills` section?
- `docs/agents/`: does a prior run's output already exist?
- `.scratch/`, `GLOSSARY.md`, `docs/adr/`: any existing conventions worth
  keeping? If existing glossary or ADR artifacts sit at paths that conflict with
  the convention about to be recorded, flag them for reconciliation with the
  user; never move or copy files silently.

### 2. Present findings and drafts

Summarise what exploration found, flag any existing conventions worth keeping
and any stale-layout artifacts to reconcile, then show the user drafts of:

- `docs/agents/issue-tracker.md`, starting from
  [templates/issue-tracker.md](templates/issue-tracker.md)
- `docs/agents/domain.md`, starting from
  [templates/domain.md](templates/domain.md)
- The `## Agent skills` block shown below

Let them edit; write only after they approve. Never overwrite an existing
`docs/agents/issue-tracker.md` or `docs/agents/domain.md` without explicit
confirmation.

**Pick the file for the `## Agent skills` block:**

- If `CLAUDE.md` exists, edit it.
- Else if `AGENTS.md` exists, edit it.
- If neither exists, ask the user which one to create; don't pick for them.

If a `## Agent skills` block already exists, update it in-place without
duplicating it or disturbing surrounding edits. The block:

```markdown
## Agent skills

Issue tracker and domain doc conventions are recorded in
`docs/agents/issue-tracker.md` and `docs/agents/domain.md`. Follow those files;
don't assume defaults.
```

### 3. Done

Tell the user setup is complete and that they can edit `docs/agents/*.md`
directly later.
