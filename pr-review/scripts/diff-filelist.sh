#!/usr/bin/env bash
# diff-filelist.sh — write a markdown checklist of files changed between two branches.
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

added=()
modified=()
deleted=()
renamed=()

while IFS=$'\t' read -r status p1 p2; do
  case $status in
    A) added+=("$p1") ;;
    M) modified+=("$p1") ;;
    T) modified+=("$p1 (type change)") ;;
    U) modified+=("$p1 (unmerged)") ;;
    D) deleted+=("$p1") ;;
    R*) renamed+=("$p2 (renamed from $p1)") ;;
    C*) renamed+=("$p2 (copied from $p1)") ;;
    *) modified+=("$p1 (git status: ${status%??})") ;;
  esac
done < <(git diff -M --name-status "$BASE"..."$HEAD")

render_group() {
  local title=$1
  shift
  local n=$#
  [ "$n" -eq 0 ] && return 0
  local items
  items=$(printf '%s\n' "$@" | LC_ALL=C sort | sed 's/^/- \[ \] /')
  printf '### %s (%d)\n\n%s\n\n' "$title" "$n" "$items"
}

total=$(( ${#added[@]} + ${#modified[@]} + ${#deleted[@]} + ${#renamed[@]} ))
mkdir -p "$(dirname "$OUT")"

{
  printf '# PR file list: %s → %s\n\n' "$HEAD" "$BASE"
  printf -- '- Diff: `git diff --name-status %s...%s`\n\n' "$BASE" "$HEAD"
  if [ "$total" -eq 0 ]; then
    printf 'No differences found between the two branches.\n'
  else
    printf 'Total: %d files (%d added, %d modified, %d deleted, %d renamed/copied)\n\n' \
      "$total" "${#added[@]}" "${#modified[@]}" "${#deleted[@]}" "${#renamed[@]}"
    printf '## Files to review\n\n'
    render_group "Added" ${added[@]+"${added[@]}"}
    render_group "Modified" ${modified[@]+"${modified[@]}"}
    render_group "Deleted" ${deleted[@]+"${deleted[@]}"}
    render_group "Renamed / copied" ${renamed[@]+"${renamed[@]}"}
  fi
} > "$OUT"

echo "Wrote $total file(s) to $OUT: ${#added[@]} added, ${#modified[@]} modified, ${#deleted[@]} deleted, ${#renamed[@]} renamed/copied"
