#!/usr/bin/env bash
# diff-filelist.sh — write a flat markdown checklist of files changed between two branches.
#
# Usage: diff-filelist.sh <base-ref> <head-ref> <output-file>
#   base-ref  target branch of the PR (the PR merges head into base)
#   head-ref  source branch of the PR
#
# Uses a three-dot diff (base...head): the changes head introduces since it
# diverged from base — the same view GitHub shows for a pull request.
# Run from the repository root; the output path is relative to the CWD.
set -euo pipefail

if [ "$#" -ne 3 ]; then
  echo "Usage: $0 <base-ref> <head-ref> <output-file>" >&2
  exit 2
fi

BASE=$1
HEAD=$2
OUT=$3

for ref in "$BASE" "$HEAD"; do
  if ! git rev-parse --verify --quiet "$ref^{commit}" >/dev/null 2>&1; then
    echo "error: unknown git ref: $ref" >&2
    exit 1
  fi
done

entries=()
added=0
modified=0
deleted=0
renamed=0

while IFS=$'\t' read -r status p1 p2; do
  case $status in
    A) entries+=("$p1"); added=$((added + 1)) ;;
    M) entries+=("$p1"); modified=$((modified + 1)) ;;
    T) entries+=("$p1 (type change)"); modified=$((modified + 1)) ;;
    D) entries+=("$p1"); deleted=$((deleted + 1)) ;;
    R*) entries+=("$p2 (renamed from $p1)"); renamed=$((renamed + 1)) ;;
    C*) entries+=("$p2 (copied from $p1)"); renamed=$((renamed + 1)) ;;
    *) entries+=("$p1 (git status: ${status%??})"); modified=$((modified + 1)) ;;
  esac
done < <(git diff -M --name-status "$BASE"..."$HEAD")

total=${#entries[@]}
mkdir -p "$(dirname "$OUT")"

{
  printf '# PR file list: %s → %s\n\n' "$HEAD" "$BASE"
  printf -- '- Diff: `git diff --name-status %s...%s`\n\n' "$BASE" "$HEAD"
  if [ "$total" -eq 0 ]; then
    printf 'No differences found between the two branches.\n'
  else
    printf 'Total: %d files (%d added, %d modified, %d deleted, %d renamed/copied)\n\n' \
      "$total" "$added" "$modified" "$deleted" "$renamed"
    printf '## Files to review\n\n'
    printf '%s\n' "${entries[@]}" | LC_ALL=C sort | sed 's/^/- [ ] /'
  fi
} > "$OUT"

echo "Wrote $total file(s) to $OUT: $added added, $modified modified, $deleted deleted, $renamed renamed/copied"
