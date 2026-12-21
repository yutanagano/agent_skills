---
name: domain-modeling
description: Build and sharpen a project's domain model. Use when discussing codebase terminology, writing or editing a GLOSSARY.md, or recording or editing an ADR.
---

# Domain Modeling

Actively build and sharpen the project's domain model as you design. This is the
_active_ discipline: challenging terms, inventing edge-case scenarios, and
writing the glossary and decisions down the moment they crystallise. (Merely
_reading_ `GLOSSARY.md` for vocabulary is not this skill: that's a one-line
habit any skill can do. This skill is for when you're changing the model, not
just consuming it.)

## Resolve domain-doc locations

The convention file recorded by the setup skill — `docs/agents/domain.md` — is
the single source of truth for where the glossary and ADRs live and what format
they use. Consult it before every domain-doc write, not only when files are
first created: the convention is authoritative on every run, even if artifacts
already exist at other paths. Never move or copy existing files; reconciling a
stale layout belongs to the setup skill, done with the user.

Resolve the locations from the convention file:

- **No convention file**: suspend glossary and ADR writes for the session.
  Continue the interview and all discussion. Tell the user no convention is
  recorded and they should run the setup skill to enable recording.
- **Convention file exists but records no glossary/ADR locations**: suspend
  writes the same way, but the message says the convention file exists and the
  locations need to be added to it. Never fall back to default paths.
- **Convention records the locations**: write resolved terms and ADRs there.

Format follows the same precedence: a format the convention records wins; when
the convention is silent on format, fall back to the built-in
[GLOSSARY-FORMAT.md](GLOSSARY-FORMAT.md) and
[ADR-FORMAT.md](ADR-FORMAT.md).

Create files lazily: only when you have something to write. Create the glossary
when the first term is resolved; create the ADR directory and its first ADR when
the first decision is recorded.

## During the session

### Challenge against the glossary

When the user uses a term that conflicts with the existing language in
`GLOSSARY.md`, call it out immediately. "Your glossary defines 'cancellation' as
X, but you seem to mean Y. Which is it?"

### Sharpen fuzzy language

When the user uses vague or overloaded terms, propose a precise canonical term.
"You're saying 'account': do you mean the Customer or the User? Those are
different things."

### Discuss concrete scenarios

When domain relationships are being discussed, stress-test them with specific
scenarios. Invent scenarios that probe edge cases and force the user to be
precise about the boundaries between concepts.

### Cross-reference with code

When the user states how something works, check whether the code agrees. If you
find a contradiction, surface it: "Your code cancels entire Orders, but you just
said partial cancellation is possible. Which is right?"

### Update GLOSSARY.md inline

When a term is resolved, update the glossary at the resolved location right
there. Don't batch these up: capture them as they happen. Use the format the
convention records, falling back to [GLOSSARY-FORMAT.md](GLOSSARY-FORMAT.md).

`GLOSSARY.md` should be totally devoid of implementation details. Do not treat
`GLOSSARY.md` as a spec, a scratch pad, or a repository for implementation
decisions. It is a glossary and nothing else.

### Offer ADRs sparingly

Only offer to create an ADR when it meets the bar in
[ADR-FORMAT.md](ADR-FORMAT.md). When one is warranted, write it to the resolved
ADR location using the format the convention records, falling back to the format
in [ADR-FORMAT.md](ADR-FORMAT.md).
