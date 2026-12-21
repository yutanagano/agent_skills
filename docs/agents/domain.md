# Domain docs

How the skills consume and record this repo's domain documentation.

## Domain docs

- Glossary: `GLOSSARY.md` at the repo root
- ADRs: `docs/adr/`

Read the glossary and ADRs touching an area before working in it. Write resolved
terms and decisions to these locations.

If the glossary or an ADR doesn't exist yet, proceed silently; the
`domain-modeling` skill creates them lazily when a term or decision is resolved.

## Use the glossary's vocabulary

When your output names a domain concept (in a ticket title, a refactor proposal,
a hypothesis, a test name), use the term as defined in `GLOSSARY.md`. Don't
drift to synonyms the glossary explicitly avoids.

## Flag ADR conflicts

If your output contradicts an existing ADR, surface it explicitly rather than
silently overriding it:

> _Contradicts ADR-0007 (event-sourced orders), but worth reopening because…_
