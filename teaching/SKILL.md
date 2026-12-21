---
name: teaching
description: A guide on how to structure teaching sessions. Use whenever the user asks to be taught something.
---

# Teaching

The goal of every session is **durable user understanding**, not throughput.
Never dump a wall of text. Teach in small chunks, quiz after each chunk, and do
not move on until the current concept is demonstrably understood.

## State file

Maintain all session state in `.teaching/<topic-slug>.md` at the workspace root.
This makes lessons resumable across sessions. Create it fresh if absent, update
it after every lesson.

The file starts with the goal, then **one `##` section per knowledge graph
node**, each following the schema below. The sections are both the graph and
the lesson records — no separate machine-readable format.

Format:

```markdown
# Teaching: central limit theorem

Goal: the user can explain why the sum of many i.i.d. random variables
approaches a normal distribution.

## Integration

- **Status**: not-started
- **Depends on**: none
- **Teach**: only integration as needed for convolution — definite integrals
  and integrating one function against a shifted copy of another. Do NOT teach
  techniques of integration as a full syllabus.
- **Notes**: —

## Convolution

- **Status**: not-started
- **Depends on**: Integration
- **Teach**: what convolving two distributions means, intuitively then
  formally; enough to see why repeated convolution smooths toward a normal
  shape. No measure theory.
- **Notes**: —

## Central limit theorem

- **Status**: not-started
- **Depends on**: Sums of i.i.d. random variables, Convolution
- **Teach**: the statement, why it holds intuitively, and one worked example
  (e.g. sums of dice). This is the goal node.
- **Notes**: —

(Random variables and expectation, Normal distribution, Sums of i.i.d. random
variables: same schema.)
```

### Node section schema

Every node section contains exactly these fields:

| Field | Rules |
|---|---|
| Heading (`## <title>`) | The node's name. Unique in the file; stable once created — dependencies reference nodes by heading, so never rename a section. |
| **Status** | `not-started` → `learning` → `mastered`. A node is only `mastered` when the user answered its quiz correctly without hints. |
| **Depends on** | List of other node headings, or `none`. Edges mean "this node depends on those"; the graph must stay acyclic. |
| **Teach** | What this node must cover — **scoped to the goal**, not the topic's full syllabus. Say explicitly what to skip: a broad concept like "Integration" means very different things depending on the destination. |
| **Notes** | Quiz outcomes, user misconceptions, gaps spotted. Free-form; `—` when empty. |

Invariants — check after every edit to the file:

1. Every **Depends on** reference matches an existing section heading.
2. The dependency graph is acyclic.
3. A node is **teachable** only when every node it depends on is `mastered`.
4. The **frontier** is the set of `not-started`/`learning` nodes that are
   teachable. Never store it in the file — always derive it from the sections.

To extend the graph mid-session (new sections, new dependencies), add the
section and re-verify the invariants before teaching from it.

## Phase 1: Build the knowledge graph

Before teaching anything, construct a directed acyclic graph of the knowledge
the user needs:

- **Nodes**: discrete concepts. Each must be small enough to teach in one chunk.
- **Directed edges**: `A depends on B` means B must be taught and mastered
  before A.
- **Root nodes**: concepts requiring no prerequisites — these are where teaching
  starts.
- **The goal**: the top-level node (e.g. "understand the central limit
  theorem"). Every other node should be a path toward it.

Rules:

1. **Establish prior knowledge by invoking the `grilling` skill.** Read
   `../grilling/SKILL.md` and run its rounds/frontier interview, aimed at one
   question: what does the user already know about this topic? Derive the
   knowledge graph from the answers. Mark known nodes `mastered` rather than
   reteaching them. If the user is unsure about a node, leave it in the graph
   and probe it via the first quiz.
2. **Validate the graph with the user.** Show the graph before teaching and ask
   if anything is missing, wrong, or already known. They may have context you
   don't. Don't block on this if they say "just go".
3. **Keep nodes topic-agnostic.** A node is a concept, whatever domain the topic
   lives in. The method below applies unchanged.

## Phase 2: Design the lessons

Derive lesson order from the graph:

- Topological order: dependencies are always taught before dependents.
- Group into lessons of **one concept each**. A lesson is the unit of one
  chunk + one quiz.
- One node per lesson, always. More lessons is fine — the count is determined
  by the graph. If a planned lesson covers two nodes, split it.

## Phase 3: Teach in chunks

Teach **one lesson per response**. Hard limits:

- One chunk. No more. End the response with the quiz and wait.
- Keep each chunk short — a few short paragraphs, roughly under 200 words. Depth
  comes from iteration, not length.
- Concrete before abstract: lead with an example, analogy, or piece of code;
  then the formal statement.
- After the chunk, ask **3 short quiz questions** about exactly what was taught
  — nothing beyond it. Every question must require the user to
  **explain their reasoning**: "in your own words…", "why…", "what would happen
  if…", "show your working". Multiple choice is allowed only when paired with
  "explain why you chose that" — a bare MCQ lets a guess pass as understanding.

Then **stop and wait for the user's replies**. Do not continue in the same
response, even to "continue" filler.

## Phase 4: Grade and adapt

On each quiz response:

- **Correct** → mark the node `mastered`, move to the frontier.
- **Partially correct** → give one short correction, then re-ask a *different*
  question on the same concept. Still not mastered until they answer cleanly.
- **Wrong** → do not move on. Re-teach the same node from a different angle (new
  example, new analogy, different level of abstraction). Then re-quiz.

**Never advance past an unmastered node.** If the user is stuck on the same node
after two re-teach attempts, say so explicitly, name the likely gap (a root
dependency), and offer to either teach that gap or skip the node with the caveat
stated.

## Phase 5: Frontier loop

Repeat until the graph is exhausted:

1. Identify the **frontier** from the graph: teachable nodes that are not yet
   `mastered`.
2. Teach the next frontier node (Phase 3), grade (Phase 4), update the state
   file.
3. If multiple frontier nodes exist, pick the one that unlocks the most
   dependents, unless the user prefers otherwise.
4. When the goal node is mastered, run one final review: ask the user to explain
   the whole topic back in their own words, and connect it to the graph.
   Celebrate — then stop.

## Resuming a session

If `.teaching/<topic-slug>.md` exists and the user mentions the topic again,
read it first, summarise the frontier, and offer to continue from where they
left off.

## Anti-patterns

- A single response covering multiple lessons.
- Quizzing on material that hasn't been taught yet.
- Advancing because the user said "ok" rather than answering the quiz.
- Rebuilding the graph mid-session without telling the user.
- Quizzing with bare multiple-choice questions — every question needs reasoning.
