<!-- file: templates/agent-tasks-ORCHESTRATION.md -->
<!-- version: 0.1.1 -->
<!-- guid: e11aefd9-27d3-4fdf-b426-d577d936c5c8 -->
<!-- last-edited: 2026-07-05 -->
<!--
TEMPLATE agent-tasks-ORCHESTRATION. Placeholders: {{DATE}} {{UUID}} {{DOCS_ROOT}} {{GATE_CMD}} {{DEFAULT_BRANCH}} {{COMMIT_TRAILER}}. Output: {{DOCS_ROOT}}/agent-tasks/ORCHESTRATION.md (UPPERCASE). Seed whenever {{DOCS_ROOT}}/agent-tasks/ORCHESTRATION.md is ABSENT at Tier L (GREENFIELD or PARTIAL); never overwrite when present (NATIVE). When emitting: drop everything above the second file: header.
-->
<!-- file: {{DOCS_ROOT}}/agent-tasks/ORCHESTRATION.md -->
<!-- version: 1.0.0 -->
<!-- guid: {{UUID}} -->
<!-- last-edited: {{DATE}} -->

# Agent-Tasks Orchestration — Coordinator + Worker Protocol

## Roles

- **Coordinator** (strong model): owns ALL git/gh — push, PR, merge, rebases. Reviews ⚠-flagged tasks line by line.
- **Workers** (per-task tier from the brief): edit ONLY inside their assigned worktree; NEVER run `git push`, `gh pr`, or merge; report done with the acceptance checklist ticked.

## Per-task loop

1. Coordinator sets up the worktree (or worker runs the brief's ⛔ START HERE verbatim).
2. Worker executes the brief exactly; stops and reports if any acceptance criterion fails.
3. Coordinator gates the worktree: `{{GATE_CMD}}` must pass locally.
4. Coordinator commits (conventional message from the brief, trailer `{{COMMIT_TRAILER}}`), pushes, opens PR, merges with `--rebase` (rebase/FF only — never squash).
5. **Sibling-rebase loop:** after EVERY merge, rebase all open sibling worktrees onto `origin/{{DEFAULT_BRANCH}}` before dispatching the next wave.

## Conflict escalation ladder

clean rebase → conflict-resolver subagent (Sonnet-class; only for 1–3 small files / <30 conflict markers) → file-copy cherry-pick fallback (abort rebase, `git checkout {{DEFAULT_BRANCH}} -- <files>`, reconcile per file) → mark `rebase_blocked` + escalate to a human.

## Waves

Respect each workstream's orchestration.md. Two tasks that touch the same file are NEVER co-scheduled; the later starts only after the earlier PR merges and its worktree rebases.

## Subagent capability roster

| Capability | Typical tier |
|---|---|
| code-exploration | Haiku/Sonnet-class |
| go-backend / <primary-language> | Sonnet-class |
| frontend | Sonnet-class |
| test-writing | Sonnet-class |
| documentation | Haiku-class |
| conflict-resolution | Sonnet-class |

## Definition of Done (every task)

- [ ] Worktree created off fresh `origin/{{DEFAULT_BRANCH}}`
- [ ] All acceptance criteria in the brief checked
- [ ] Changed-package tests pass locally; new behavior tested
- [ ] File headers bumped on every touched file
- [ ] Conventional commit with trailer
- [ ] PR rebase-merged; worktree removed

## Dispatch preamble (paste before a brief)

> You are an autonomous coding agent. Execute this task exactly. Do not skip the START HERE setup. Stop and report if any acceptance criterion fails.
