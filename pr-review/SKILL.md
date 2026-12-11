---
name: pr-review
description: Interactive, file-by-file pull request review with a file checklist and an issues log. Use when the user explicitly starts a PR review.
disable-model-invocation: true
---

# PR review

Interactive, file-by-file pull request review. You maintain two files in the
repository root — `pr-review/files.md` (checklist) and `pr-review/issues.md`
(log) — and the user directs the pace.

## Step 0 — Locate the repository

Find the repo root (`git rev-parse --show-toplevel`) and run all subsequent
commands from there.

## Step 1 — Confirm the refs

Confirm with the user: `base` (the branch the PR merges into) and `head` (the
branch it merges from). If the user already named them, confirm those instead
of asking. Do not guess.

## Step 2 — Create the state files

If `pr-review/files.md` does not exist, run (script path is relative to this
skill's directory):

```console
bash scripts/diff-filelist.sh <base> <head> pr-review/files.md
```

It writes a `- [ ]` checklist of every changed file, using a three-dot diff
(`base...head`) — the same view GitHub shows. The diff compares refs, so it
works whatever branch is checked out. If the working tree is not on `<head>`,
read file contents with `git show <head>:<path>` (for a file deleted on
`<head>`, show the `<base>` version).

If `pr-review/issues.md` does not exist, create it from
`references/issues-template.md` (relative to this skill's directory), filling
in the branch names.

If either file already exists, ask the user for one of the following options:

1. Overwrite it
2. Keep the current one (for `files.md`: regenerate the list but carry over
   ticked items and their `(skipped by user)` notes)
3. Cancel the review

## Step 3 — Review loop

Repeat until every checkbox in `pr-review/files.md` is ticked:

1. **Ask which file to review next and wait.** Do not choose for the user.
   - File not on the list: say so, and ask whether to add it or pick another.
   - Skip requested (e.g. generated code): tick with a `(skipped by user)`
     note.
2. For the chosen file, provide:
   - **Context:** what the file does and its role in the codebase.
   - **Diff summary:** what changed between base and head
     (`git diff -M <base>...<head> -- <file>`), grouped by theme.
   - **Diff:** the raw diff for the file
     (`git diff -M <base>...<head> -- <file>`), printed in a fenced diff
     code block so the user can see the concrete changes. If the diff
     exceeds ~1000 lines, print the first 1000 lines and say the rest was
     omitted.
   - **Issues found:** bugs, security, error-handling gaps, notable design
     concerns — each with a severity (critical / major / minor) and a line or
     hunk reference.
3. Ask the user which issues they would like to log for this file — among the
   issues you found and any they raise themselves. Not every issue you find
   will be worth logging; the user decides.
4. Log exactly those issues under "Issues" in `pr-review/issues.md`: one
   bullet per issue, tagged with the file path. The review never fixes code.
5. **Hard gate:** wait until the user _explicitly_ says they are happy with
   this file's review. Silence, or an "ok" answering step 3, is not approval.
6. Only then tick the file's checkbox and go back to step 1.

## Step 4 — Wrap-up

When every file is ticked:

- Set `## Status` in `pr-review/issues.md` to `Complete`.
- Summarise the PR: files reviewed (and skipped), issue counts by severity, and
  anything flagged but not addressed.
- Offer to draft PR comments or a summary from the log. Do not post, commit, or
  modify anything unless asked.

## Rules

- Read-only with respect to the codebase: the only files you write are
  `pr-review/files.md` and `pr-review/issues.md`.
- Review renamed files under the new name; note the old name.
