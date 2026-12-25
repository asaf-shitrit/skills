#!/usr/bin/env bash
# Blocks edits to migrations that are already in git. New ones are fine.
# Needs jq and git. Exit 2 blocks the edit; exit 0 leaves it to normal permissions.

input=$(cat)
file=$(jq -er '.tool_input.file_path' <<<"$input" 2>/dev/null) || {
  echo "Blocked: the migration guard couldn't read its input. Check that jq is installed." >&2
  exit 2
}

case "$file" in
  */migrations/*) ;;
  *) exit 0 ;;
esac

[ -e "$file" ] || exit 0 # a new file

name=$(basename "$file")
git -C "$(dirname "$file")" ls-files --error-unmatch -- "$name" >/dev/null 2>&1
case $? in
  0) echo "Blocked: $name is already committed, and may have run elsewhere. Add a new migration that makes the change instead." >&2 ;;
  1) exit 0 ;; # not in git yet
  *) echo "Blocked: couldn't check whether $name is in git." >&2 ;;
esac
exit 2
