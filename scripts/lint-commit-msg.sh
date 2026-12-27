#!/usr/bin/env bash
set -euo pipefail

# Validates a commit message against Conventional Commits 1.0.0:
# <type>[optional (scope)][optional !]: <description>

if [ "$#" -lt 1 ]; then
  echo "Usage: $0 <commit-msg-file | --message \"...\">" >&2
  exit 2
fi

if [ "$1" = "--message" ]; then
  subject="$(printf '%s' "${2:-}" | head -n 1)"
else
  subject="$(head -n 1 "$1")"
fi

# Allow git-generated Merge / Revert subjects
if printf '%s\n' "$subject" | grep -Eq '^(Merge |Revert ")'; then
  exit 0
fi

PATTERN='^(feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert)(\([a-z0-9._/-]+\))?!?: .{1,100}$'

if ! printf '%s\n' "$subject" | grep -Eq "$PATTERN"; then
  echo "ERROR: Commit message does not follow Conventional Commits:" >&2
  echo "  $subject" >&2
  echo "" >&2
  echo "Expected format: <type>[optional (scope)][!]: <description>" >&2
  echo "Allowed types: feat, fix, docs, style, refactor, perf, test, build, ci, chore, revert" >&2
  echo "Example: feat(shared): add offline item sync" >&2
  exit 1
fi
