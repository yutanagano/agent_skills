---
name: pr-review
description: Interactive, grouped pull request review with an ordered file checklist and an issues log. Use when the user explicitly starts a PR review.
disable-model-invocation: true
---

# PR review

Interactive, group-by-group pull request review. You maintain two files in
the repository root — `pr-review/files.md` (ordered, grouped checklist) and
`pr-review/issues.md` (log). You choose the groups and review order to
optimise the user's understanding of the PR; the user confirms or overrides
your choice as you go.

## Step 0 — Locate the repository

Find the repo root (`git rev-parse --show-toplevel`) and run all subsequent
commands from there.

## Step 1 — Confirm the refs

Confirm with the user: `base` (the branch the PR merges into) and `head` (the
branch it merges from). If the user already named them, confirm those instead
of asking. Do not guess.

## Step 2 — Build the grouped review plan

If `pr-review/files.md` does not exist:

1. Run (script path is relative to this skill's directory):

   ```console
   bash scripts/diff-filelist.sh <base> <head> pr-review/files.md
   ```

   It writes a flat `- [ ]` checklist of every changed file (sorted by path),
   using a three-dot diff (`base...head`) — the same view GitHub shows. The
   diff compares refs, so it works whatever branch is checked out.

2. Before asking the user anything, read the diff of **every** changed file
   (`git diff -M <base>...<head> -- <file>`; where a file is small, skim its
   head-side content with `git show <head>:<path>` so you understand its role).

3. Rewrite `pr-review/files.md`, clustering the flat list into **theme
groups** and ordering them to optimise a human's understanding of the PR:
   - Group files whose diffs are semantically related (a schema change with
     its migration and callers; a feature with its tests) so they can be
     reviewed together. Files that genuinely stand alone become single-file
     groups.
   - Order the groups: foundational definitions first (types, schemas,
     interfaces, config keys, migrations), then core implementation, then
     callers/consumers, then tests, then docs, generated code, lockfiles,
     and other noise last.
   - Put the highest-risk or largest group after enough context exists to
     understand it.

   Format — numbered groups, each with a theme line and one numbered line
   per file:

   ```markdown
   # PR review order: <head> → <base>

   Total: <n> files in <m> groups

   ## <i>. <theme> (<count> files)

   1. [ ] `<path>` — <1–2 lines: what changed and its role in the PR>
   ...
   ```

   Optional marker: append `(candidate skip: <reason>)` to a file's line for
   generated code, lockfiles, or pure renames, so the user can dismiss them
   quickly. Every file from the script's list must appear exactly once, in
   exactly one group.

If `pr-review/issues.md` does not exist, create it with the header below,
filling in the branch names:

```markdown
# PR Issues — <head> → <base>

## Status

In progress

## Issues
```

Each logged issue is a section: a short-title header, then fixed fields in
this order:

```markdown
### <short title>

- **Severity:** critical | major | minor
- **Files:** <sublist — one entry per affected file: `path:line-or-hunk` — with a note on that side if needed>
- **Description:** <the issue, prose; a sublist if it has distinct sub-points>
```

Severity grades:

- **critical** — breaks correctness, security, or data (bugs, injection, data
  loss); must be fixed before merge
- **major** — wrong or unsafe behaviour in realistic scenarios, or a design
  concern with real consequences; should be fixed or explicitly accepted
  before merge
- **minor** — style, clarity, or edge cases with limited impact; fix when
  convenient, fine to defer

If either file already exists, ask the user for one of the following options:

1. Overwrite it
2. Keep the current one (for `files.md`: regenerate the grouping and order
   but carry over ticked items and their `(skipped by user)` notes)
3. Cancel the review

## Step 3 — Review loop

Repeat until every checkbox in `pr-review/files.md` is ticked:

1. **Propose the next unticked group and wait.** The user confirms,
   overrides (naming different files), or reorders groups or files.
   - File not on the list: say so, and ask whether to add it (and to which
     group) or pick another.
   - Skip requested (e.g. generated code): tick that file with a
     `(skipped by user)` note, without affecting its group-mates. Offer the
     `(candidate skip)` items in bulk if the user wants.
   - A group whose files are all ticked (e.g. skipped or carried over) is
     complete — move to the next group.
2. For the proposed group, provide **one subsection per file**:
   - **Context:** what the file does and its role in the PR (build on the
     one-liner from `files.md` and on groups reviewed earlier).
   - **Diff summary:** what changed between base and head
     (`git diff -M <base>...<head> -- <file>`), grouped by theme.
   - **Diff:** the raw diff for the file
     (`git diff -M <base>...<head> -- <file>`), printed in a fenced diff
     code block so the user can see the concrete changes. The ~1000-line cap
     applies per file; if exceeded, print the first 1000 lines and say the
     rest was omitted.
   Then provide **issues found for the group as a whole**:
   - bugs, security, error-handling gaps, notable design concerns — including
     cross-file issues between the group's files, each with a severity
     (critical / major / minor) and file path(s) plus a line or hunk
     reference.
3. Ask the user which issues they would like to log — among the issues you
   found and any they raise themselves. Not every issue you find will be
   worth logging; the user decides.
4. Log exactly those issues under "Issues" in `pr-review/issues.md`: one
   section per issue, following the schema from step 2 — a cross-file issue
   lists all its files as sub-entries under **Files**. The review never fixes
   code.
5. **Hard gate:** wait until the user _explicitly_ says they are happy with
   this group's review. Silence, or an "ok" answering step 3, is not approval.
6. Only then tick every file in the group and go back to step 1.

## Step 4 — Wrap-up

When every file is ticked:

- Set `## Status` in `pr-review/issues.md` to `Complete`.
- Summarise the PR: files reviewed (and skipped), issue counts by severity
  (tally the `**Severity:**` fields), and anything flagged but not addressed.
- Offer to draft PR comments or a summary from the log. Do not post, commit, or
  modify anything unless asked.

## Rules

- Read-only with respect to the codebase: the only files you write are
  `pr-review/files.md` and `pr-review/issues.md`.
- Review renamed files under the new name; note the old name.
