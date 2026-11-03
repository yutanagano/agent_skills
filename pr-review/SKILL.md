---
name: pr-review
description: Interactive, file-by-file pull request review. Generates a checklist of changed files, walks through each file the user picks (context summary, diff summary, issues), and maintains an issues log for the whole PR. Use when the user explicitly starts a PR review.
disable-model-invocation: true
---

# PR review

Interactive, file-by-file pull request review. You maintain two markdown files
— `pr-review/files.md` (checklist) and `pr-review/issues.md` (log) — and the
user directs the pace. Never skip a hard gate.

## Step 0 — Locate the repository

Both state files live in the repository root. Find it (`git rev-parse
--show-toplevel`) and run all subsequent commands from there.

## Step 1 — Confirm the branches

Ask for the base and head you will use and get the user's confirmation. Here,
`base` is the branch the PR merges into (target), and `head` is the branch it
merges from (source).

If the user has already named branches (in their request or on the command),
present those for confirmation instead of asking from scratch. If the refs are
not unambiguous, ask. Do not guess.

## Step 2 — Generate the file list

Check if the `pr-review/files.md` already exists in the repository root.

### If the file does not exist

Run the commands shown below:

```console
mkdir -p pr-review
bash scripts/diff-filelist.sh <base> <head> pr-review/files.md
```

`scripts/diff-filelist.sh` is relative to this skill's directory. It writes
`pr-review/files.md`: a `- [ ]` checklist of every file added, modified,
deleted, or renamed, using a three-dot diff (`base...head`) — the same view
GitHub shows for the PR.

The diff compares refs, so it is correct whatever branch is currently
checked out. If the working tree is not on `<head>`, read file contents with
`git show <head>:<path>` instead of the checked-out files. For a file
deleted on `<head>`, show the `<base>` version (that is what was deleted) or
describe it from context — do not use `git show <head>:<path>` for it.

### If the file already exists

Alert the user and ask them to pick between the following three options:

1. Overwrite `pr-review/files.md`
2. Generate a new `pr-review/files.md` preserving currently ticked files:
   - If the user picks this option, first read the current list, note the files
     that are ticked, then only after doing so, generate the new list, then
     tick the boxes for files that were ticked in the previous list and still
     appear (preserving any (skipped by user) notes).
3. Cancel the review

## Step 3 — Create the issues log

Check if the `pr-review/issues.md` already exists in the repository root.

### If the file does not exist

Create `pr-review/issues.md` from `references/issues-template.md` (relative
to this skill's directory), filling in the branch names. This log
accumulates every issue to address across the whole PR.

### If the file already exists

Alert the user and ask them to pick between the following three options:

1.  Overwrite `pr-review/issues.md`
2.  Continue editing the current `pr-review/issues.md`
3.  Cancel the review

## Step 4 — Review loop

Repeat this cycle until every checkbox in `pr-review/files.md` is ticked:

1. **Ask which file to review next and wait.** Do not choose for the user.
   - If the user names a file that is not on the list, say so and ask whether
     to add it or pick another.
   - If the user says to skip a file (e.g. generated or vendored code), tick it
     as `- [x]` with a `(skipped by user)` note next to it and move on.
2. Once the user names a file, provide:
   - **Context:** a high-level summary of what is in the file and the role it
     plays in the codebase. Read enough surrounding code to be accurate.
   - **Diff summary:** what changed between base and head for this file
     (`git diff -M <base>...<head> -- <file>`), grouped by change/theme, not line
     by line.
   - **Issues found:** bugs, correctness problems, security concerns,
     error-handling gaps, and notable design concerns. Give each a severity
     (critical / major / minor) and a line or hunk reference.
3. **Ask the user** whether they have any issues they would like to address
   regarding this file.
4. For each issue that the user wants to make a note of, record it in
   `pr-review/issues.md` under "Issues", one bullet per issue, tagged with the
   file path. These are logged for the user (or a later session) to address;
   the review itself never fixes code.
5. **Hard gate:** wait until the user _explicitly_ says they are happy with the
   review of this file. Silence, or an "ok" that answers the question in step
   3, is not approval.
6. Only then:
   - Tick the file's checkbox in `pr-review/files.md` (`- [ ]` becomes
     `- [x]`).
   - Report how many files remain and ask which file to review next (back to
     step 1 of this cycle).

## Step 5 — Wrap-up

When every file is ticked:

- Set the text under `## Status` in `pr-review/issues.md` to `Complete`.
- Summarise the PR: files reviewed (and skipped), issues logged with severity
  counts, and anything flagged but not yet addressed.
- Offer to draft PR comments or a summary from the log. Do not post, commit, or
  modify anything unless asked.

## Rules

- Read-only with respect to the codebase: never edit, stage, or commit files in
  the codebase. The only files you write are `pr-review/files.md` and
  `pr-review/issues.md`.
- Never advance past a hard gate without an explicit user statement.
- Review renamed files under the new name; note the old name.
- If the user changes the refs mid-review, confirm, then regenerate
  `pr-review/files.md` and `pr-review/issues.md` (preserve or confirm before
  overwriting an in-progress log).
- Keep the two files in sync: every ticked file went through the full cycle (or
  was explicitly skipped); every issue that the user wants to note is in the
  log.
