# Domain docs

How the skills should consume and record this repo's domain documentation.

## Domain docs

- Glossary: `GLOSSARY.md` at the repo root
- ADRs: `docs/adr/`

Read the glossary and ADRs touching an area before working in it. Write resolved
terms and decisions to these locations.

If the glossary or an ADR doesn't exist yet, **proceed silently**. Don't flag
their absence; don't suggest creating them upfront. The `domain-modeling` skill
(reached via the `grill-me` skill) creates them lazily, when terms or decisions
actually get resolved.

## Use the glossary's vocabulary

When your output names a domain concept (in a ticket title, a refactor proposal,
a hypothesis, a test name), use the term as defined in the glossary. Don't drift
to synonyms the glossary explicitly avoids.

If the concept you need isn't in the glossary yet, that's a signal: either
you're inventing language the project doesn't use (reconsider), or there's a
real gap (note it for the `domain-modeling` skill).

## Flag ADR conflicts

If your output contradicts an existing ADR, surface it explicitly rather than
silently overriding it:

> _Contradicts ADR-0007 (event-sourced orders), but worth reopening because…_
