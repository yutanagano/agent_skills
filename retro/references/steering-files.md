# Steering Files

How to write and prune the documents an agent consumes: `AGENTS.md` /
`CLAUDE.md`, `CODING_STANDARDS.md`, and the docs they point at. Distilled from
the writing-for-agents discipline.

## Context pointers

A **context pointer** is a reference held in the agent's context that names
out-of-context material and encodes the condition for reaching it: a skill's
description, or a line in `AGENTS.md` naming a doc. The pointer's _wording_, not
its target, decides when the agent reaches the material, and how reliably. A
must-have target behind a weakly worded pointer is a variance bug: sharpen the
wording first, and inline the material only if sharpening fails.

A pointer does two jobs: state what the material is, and list the **branches**
that should trigger reaching it. Every word of an always-loaded pointer costs on
every turn, so it earns even harder pruning than the body:

- **Front-load the leading word**: the pointer is where it does its triggering
  work.
- **One trigger per branch.** Synonyms that rename a single branch are one
  branch written twice; collapse them and keep only genuinely distinct branches.
- **Cut identity the body already carries.**

## The two loads

Every document and pointer spends one of two budgets:

- **Context load** is the cost of always-loaded material on the agent's window:
  an `AGENTS.md` line, a skill description. It spends tokens and attention every
  turn whether or not it fires.
- **Cognitive load** is the cost on the human: which documents exist and when to
  reach for each. Not a cost to minimise: it is the price of human agency; spend
  it where human judgement matters, remove it where it does not.

Material reached only through a pointer escapes context load at the price of the
pointer's own line.

## Information hierarchy

Rank content by how immediately the agent needs it:

1. **In-file step**: what the agent does, in order.
2. **In-file reference**: consulted on demand.
3. **Disclosed reference**: pushed out into a separate file, reached by a
   context pointer, loaded only when the pointer fires.

The three tiers cross two content types (steps, executed in order; reference,
consulted while working) with two locations (this file, or another). A single
document can hold several tiers at once. The `retro` skill is an example: its
numbered `## Steps` are in-file steps; its `## Reference` section, consulted
while running step 3, is in-file reference; the setup skill's templates, which
live in another file behind a pointer, are disclosed references.

Push too little down and the top bloats; push too much and you hide material the
agent actually needs. **Branching** is the cleanest disclosure test: inline what
every branch needs, and push behind a pointer what only some branches reach.

**Co-location**: keep a concept's definition, rules, and caveats under one
heading rather than scattered, so reading one part brings its neighbours with
it. The test: the document should read like documentation written for the agent.

## Leading words

A **leading word** is a compact concept already living in the model's
pretraining (_lesson_, _fog of war_, _tracer bullets_) that the agent thinks
with while running the document. Repeated as a token, never as a sentence, it
anchors a whole region of behaviour in the fewest tokens, by recruiting priors
the model already holds. Prefer pretrained words over coinages: a made-up word
recruits no priors. Hunt for passages begging to collapse into a single token:

- "fast, deterministic, low-overhead" → _tight_ (a _tight_ loop).
- "a loop you believe in" → _red_, turning a fuzzy gate into a binary observable
  state.

**Prompt positively.** Negation drags the forbidden behaviour into context and
makes it _more_ available ("don't think of an elephant"). State the target
behaviour instead. A prohibition earns its place only as a hard guardrail you
cannot phrase positively; even then, pair it with the positive target.

## Pruning

- **Single source of truth**: one authoritative place per meaning, so changing
  the behaviour is a one-place edit. Duplication costs maintenance and tokens,
  and inflates a meaning's prominence past its real rank.
- **The environment is a source of truth too** (`package.json` scripts, config
  files, the directory layout, `--help` output). A document that restates it is
  a **cache**: it earns its load only by caching what lookup cannot tell you:
  the unwritten convention, the reason behind a choice, the gotcha no config
  confesses.
- **Relevance**: check every line for whether it still bears on the task.
  Without a pruning discipline the default fate is **sediment**: stale layers
  that settle because adding feels safe and removing feels risky.
- **No-ops**: an instruction the model already obeys by default pays load to say
  nothing. The test: does it change behaviour versus the default? When a
  sentence fails, delete the whole sentence rather than trim words from it.
