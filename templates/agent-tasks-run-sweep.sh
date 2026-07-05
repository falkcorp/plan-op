#!/usr/bin/env bash
# file: templates/agent-tasks-run-sweep.sh
# version: 0.1.1
# guid: 42422f90-bf3b-4933-afe5-57e661c1a36d
# last-edited: 2026-07-05
#
# TEMPLATE agent-tasks-run-sweep. Placeholders: {{UUID}} {{DATE}} {{DOCS_ROOT}}
# {{DEFAULT_BRANCH}}; the seeder also fills the <detected gate> slot in the
# GATE_CMD default below. Output: {{DOCS_ROOT}}/agent-tasks/run-sweep.sh
# (chmod +x). Seed alongside templates/agent-tasks-ORCHESTRATION.md whenever
# {{DOCS_ROOT}}/agent-tasks/ORCHESTRATION.md is ABSENT at Tier L (GREENFIELD or
# PARTIAL); never overwrite when present (NATIVE) — a repo-native sweep runner
# always wins. When emitting: keep the shebang, drop this preamble
# (repo header + TEMPLATE block); shipped content starts at '# file:' below.
#
# AUTHORING NOTE (not shipped text): STARTER extracted from a battle-tested
# harness. Setup-only by design — no network calls, no git push. Monorepo
# path-scoping is untested.

# file: {{DOCS_ROOT}}/agent-tasks/run-sweep.sh
# version: 1.0.0
# guid: {{UUID}}
# last-edited: {{DATE}}
#
# Shared sweep runner: one worktree + one paste-ready agent prompt per task.
# Setup only — never pushes, never opens PRs. The coordinator owns all git/gh
# past this point (see ORCHESTRATION.md).
#
# Usage:
#   ./run-sweep.sh <workstream>            # prepare ALL TASK-*.md in the workstream
#   ./run-sweep.sh <workstream> 01 03      # subset (two-digit task numbers)
#
# GATE_CMD: local quality gate run in each worktree before PR. Override via
# env: GATE_CMD='make ci' ./run-sweep.sh <workstream>. Default is the gate
# detected at plan time.
set -euo pipefail

[ $# -ge 1 ] || { echo "usage: ./run-sweep.sh <workstream> [NN ...]" >&2; exit 2; }
WS="$1"; shift
GATE_CMD="${GATE_CMD:-<detected gate>}"

REPO="$(git rev-parse --show-toplevel)"
WS_DIR="$REPO/{{DOCS_ROOT}}/agent-tasks/$WS"
[ -d "$WS_DIR" ] || { echo "no such workstream: $WS_DIR" >&2; exit 1; }

PREAMBLE="You are an autonomous coding agent. Execute this task exactly. Do not skip the START HERE setup. Stop and report if any acceptance criterion fails."

# Resolve requested briefs (default: every TASK-*.md in the workstream).
BRIEFS=""
if [ $# -eq 0 ]; then
  for F in "$WS_DIR"/TASK-*.md; do [ -e "$F" ] && BRIEFS="$BRIEFS $F"; done
else
  for NN in "$@"; do
    F=$(ls "$WS_DIR"/TASK-"$NN"-*.md 2>/dev/null | head -1) || { echo "no brief TASK-$NN in $WS_DIR" >&2; continue; }
    BRIEFS="$BRIEFS $F"
  done
fi
[ -n "$BRIEFS" ] || { echo "no TASK-*.md briefs found in $WS_DIR" >&2; exit 1; }

printf '%-32s %-44s %s\n' "TASK" "WORKTREE" "PROMPT"
for BRIEF in $BRIEFS; do
  BASE="$(basename "$BRIEF" .md)"                        # TASK-NN-<slug>
  NN="$(printf '%s' "$BASE" | sed -E 's/^TASK-([0-9]+)-.*/\1/')"
  SLUG="$(printf '%s' "$BASE" | sed -E 's/^TASK-[0-9]+-//')"
  WT="$REPO/.worktrees/$WS-$SLUG"
  if [ ! -d "$WT" ]; then                                # idempotent: skip existing
    git -C "$REPO" worktree add "$WT" -b "agent/$WS-$SLUG" "origin/{{DEFAULT_BRANCH}}"
  fi
  PROMPT="$WS_DIR/TASK-$NN.agent-prompt.txt"
  { printf '%s\n\n' "$PREAMBLE"; cat "$BRIEF"; } > "$PROMPT"
  printf '%-32s %-44s %s\n' "$BASE" ".worktrees/$WS-$SLUG" "$(basename "$PROMPT")"
done

echo
echo "Gate each worktree with '$GATE_CMD' before PR; coordinator owns push/PR/merge;"
echo "rebase siblings after every merge (see ORCHESTRATION.md)."
