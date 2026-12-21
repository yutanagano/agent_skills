---
name: pr-review
description: Interactive, grouped pull request review with an ordered file checklist and an issues log. Use when the user explicitly starts a PR review.
disable-model-invocation: true
---

# PR review

Group-by-group pull request review. You maintain two files in the repository
root: `pr-review/files.md` (ordered, grouped checklist) and
`pr-review/issues.md` (log). You choose the groups and review order to
optimise the user's understanding of the PR; the user confirms or overrides
as you go.

## Step 0 — Locate the repository

Run `git rev-parse --show-toplevel` and work from the repo root.

## Step 1 — Confirm the refs

Confirm `base` (the PR merges into) and `head` (it merges from) with the
user; if they already named them, confirm those. Do not guess.

## Step 2 — Build the grouped review plan

If `pr-review/files.md` does not exist:

1. Run (relative to this skill's directory):

   ```console
   bash scripts/diff-filelist.sh <base> <head> pr-review/files.md
   ```

   It writes a flat, path-sorted `- [ ]` checklist from a three-dot diff
   (`base...head`, the GitHub view); comparing refs works whatever branch is
   checked out.

2. Before asking the user anything, read the diff of **every** changed file
   (`git diff -M <base>...<head> -- <file>`; skim small files' head-side
   content with `git show <head>:<path>` to understand their role).

3. Rewrite `pr-review/files.md`, clustering the flat list into **theme
   groups** ordered for a human's understanding of the PR:
   - Group semantically related files (a schema change with its migration and
     callers; a feature with its tests); genuinely standalone files become
     single-file groups.
   - Order: foundational definitions first (types, schemas, interfaces,
     config keys, migrations), then core implementation, then callers, then
     tests, then docs, generated code, lockfiles, and other noise last.
   - Put the highest-risk or largest group after enough context exists to
     understand it.

   Format:

   ```markdown
   # PR review order: <head> → <base>

   Total: <n> files in <m> groups

   ## <i>. <theme> (<count> files)

   1. [ ] `<path>` — <1–2 lines: what changed and its role in the PR>
   ...
   ```

   Append `(candidate skip: <reason>)` to lines for generated code, lockfiles,
   or pure renames. Every file must appear exactly once, in exactly one group.

If `pr-review/issues.md` does not exist, create it with:

```markdown
# PR Issues — <head> → <base>

## Status

In progress

## Issues
```

Each logged issue is a section:

<!-- Template lines are shown verbatim and cannot be wrapped -->
<!-- rumdl-disable MD013 -->
```markdown
### <short title>

- **Severity:** critical | major | minor
- **Files:** <sublist — one entry per affected file: `path:line-or-hunk` — with a note on that side if needed>
- **Description:** <the issue, prose; a sublist if it has distinct sub-points>
```
<!-- rumdl-enable MD013 -->

Severity grades:

- **critical** — breaks correctness, security, or data (bugs, injection, data
  loss); must be fixed before merge
- **major** — wrong or unsafe behaviour in realistic scenarios, or a design
  concern with real consequences; should be fixed or explicitly accepted
  before merge
- **minor** — style, clarity, or edge cases with limited impact; fix when
  convenient, fine to defer

If either file already exists, ask the user: overwrite it; keep it (for
`files.md`: regroup and reorder, but carry over ticked items and their
`(skipped by user)` notes); or cancel the review.

## Step 3 — Review loop

Repeat until every checkbox in `pr-review/files.md` is ticked:

1. Propose the next unticked group and wait; the user confirms, overrides
   (naming different files), or reorders.
   - File not on the list: say so; ask whether to add it (and to which group)
     or pick another.
   - Requested skip: tick that file with a `(skipped by user)` note, without
     affecting its group-mates. Offer `(candidate skip)` items in bulk if the
     user wants.
   - A group with all files ticked is complete — move on.

2. For the group, run `git diff -M <base>...<head> -- <file>` per file and
   give **one subsection per file**:
   - **Context:** the file's role in the PR, building on its `files.md`
     one-liner and earlier groups.
   - **Diff summary:** what changed, grouped by theme.
   - **Diff:** the raw diff in a fenced diff code block. Cap ~1000 lines per
     file; if exceeded, print the first 1000 and say the rest was omitted.

   Then list **issues found for the group as a whole** — bugs, security,
   error-handling gaps, notable design concerns, including cross-file issues
   between the group's files — each with a severity and file path(s) plus a
   line or hunk reference.

3. Ask which issues to log — the user decides, and may raise their own.

4. Log exactly those issues under "Issues" in `pr-review/issues.md` per the
   step 2 schema; a cross-file issue lists all its files as sub-entries under
   **Files**.

5. **Hard gate:** wait until the user _explicitly_ approves this group's
   review. Silence, or an "ok" answering step 3, is not approval.

6. Only then tick every file in the group and go back to step 1.

## Step 4 — Wrap-up

When every file is ticked:

- Set `## Status` in `pr-review/issues.md` to `Complete`.
- Summarise the PR: files reviewed and skipped, issue counts by severity
  (tally the `**Severity:**` fields), and anything flagged but not addressed.
- Offer to draft PR comments or a summary from the log. Do not post, commit,
  or modify anything unless asked.

## Rules

- Read-only with respect to the codebase: the only files you write are
  `pr-review/files.md` and `pr-review/issues.md`. Never fix code.
- Review renamed files under the new name; note the old name.
