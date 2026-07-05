#!/usr/bin/env bash
# file: templates/workstream-run.sh
# version: 0.1.0
# guid: 15d46a65-d186-421a-8482-5c70c567beec
# last-edited: 2026-07-05
#
# TEMPLATE workstream-run. Placeholders: {{UUID}} {{DATE}} {{DOCS_ROOT}} {{WS}}.
# Output: {{DOCS_ROOT}}/agent-tasks/{{WS}}/run.sh (chmod +x). Emitted with EVERY
# Tier L workstream. When emitting: keep the shebang, drop this preamble (repo
# header + TEMPLATE block); shipped content starts at the '# file:' line below.
#
# AUTHORING NOTE (not shipped text): the fallback branch below is a STARTER
# script — it is less battle-tested than a repo-native harness. When the target
# repo already has {{DOCS_ROOT}}/agent-tasks/run-sweep.sh (or its own sweep
# runner), the exec line delegates and the fallback never runs.

# file: {{DOCS_ROOT}}/agent-tasks/{{WS}}/run.sh
# version: 1.0.0
# guid: {{UUID}}
# last-edited: {{DATE}}
#
# Thin wrapper for the {{WS}} workstream. See orchestration.md for wave order
# (some tasks share files and must serialize).
#   ./run.sh            # print task list + set up worktrees
#   ./run.sh 01 03      # subset (two-digit task numbers)
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WS="$(basename "$HERE")"
echo "Workstream: $WS — see orchestration.md for wave order before running tasks in parallel."
if [ -x "$HERE/../run-sweep.sh" ]; then
  exec "$HERE/../run-sweep.sh" "$WS" "$@"
fi
# Fallback (no shared run-sweep.sh): set up a worktree per requested task and
# emit a paste-ready agent prompt next to each brief.
REPO="$(git -C "$HERE" rev-parse --show-toplevel)"
BRANCH_BASE="origin/$(git -C "$REPO" symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null | sed 's|origin/||' || echo main)"
for NN in "$@"; do
  BRIEF=$(ls "$HERE"/TASK-"$NN"-*.md 2>/dev/null | head -1) || { echo "no brief TASK-$NN"; continue; }
  SLUG=$(basename "$BRIEF" .md | sed 's/^TASK-[0-9]*-//')
  git -C "$REPO" worktree add "$REPO/.worktrees/$WS-$SLUG" -b "agent/$WS-$SLUG" "$BRANCH_BASE" 2>/dev/null || true
  {
    echo "You are an autonomous coding agent. Execute this task exactly. Do not skip the START HERE setup. Stop and report if any acceptance criterion fails."
    echo; cat "$BRIEF"
  } > "$HERE/TASK-$NN.agent-prompt.txt"
  echo "prepared TASK-$NN → worktree .worktrees/$WS-$SLUG + TASK-$NN.agent-prompt.txt"
done
if [ $# -eq 0 ]; then ls "$HERE"/TASK-*.md; fi
