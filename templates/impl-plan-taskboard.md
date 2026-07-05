<!-- file: templates/impl-plan-taskboard.md -->
<!-- version: 0.1.1 -->
<!-- guid: b2639ec6-b59b-47e7-9483-e1497db1ae96 -->
<!-- last-edited: 2026-07-05 -->
<!--
TEMPLATE impl-plan-taskboard. Placeholders: {{INITIATIVE}} {{DATE}} {{TOPIC_KEBAB}} {{UUID}} {{DOCS_ROOT}} {{GATE_CMD}} {{MODEL_TIERS}} {{DEFAULT_BRANCH}}. Output: {{DOCS_ROOT}}/plans/{{DATE}}-{{TOPIC_KEBAB}}.md. Model table uses ROLE names (Haiku-class/Sonnet-class/Opus-class) resolved from the profile. Every wave row carries an Execution mode: line citing the numeric trigger. When emitting: drop everything above the second file: header.
-->
<!-- file: {{DOCS_ROOT}}/plans/{{DATE}}-{{TOPIC_KEBAB}}.md -->
<!-- version: 1.0.0 -->
<!-- guid: {{UUID}} -->
<!-- last-edited: {{DATE}} -->

# {{INITIATIVE}} Implementation Plan

Companion to:
- `{{DOCS_ROOT}}/specs/<spec-file>.md` (<finding/gap ID scheme>)

Coordination model: the coordinator reviews and owns ALL git/gh; worker subagents execute one task each in an isolated worktree, PR per task, rebase/FF merges, `{{GATE_CMD}}` gates every PR. Tasks marked **⚠ review-critical** change <irreversible surface> and require line-by-line coordinator review before merge.

## Dependency graph

```mermaid
graph TD
  subgraph P1 <Track>
    T01[T01 <short>] --> T02[T02 <short>]
  end
```

## Model assignments (authoritative — overrides per-task `Agent:` lines)

| Model | Tasks | Rationale |
|---|---|---|
| **Haiku-class** | <mechanical S tasks> | fully specified; failure cheap, caught by the gate |
| **Sonnet-class** | <standard tasks> | logic + integration; ⚠-flagged get coordinator line-review |
| **Opus/strong-class** | <irreversible-stakes tasks> | <why strongest here> |

## Parallel execution groups

| Wave | Tasks (parallel within wave) | Notes |
|---|---|---|
| W1 | <independent tasks> | no shared files. Execution mode: /parallel-sweep — trigger: ≥3 similar tasks, disjoint files |
| W2 | <tasks> | Execution mode: SERIAL WAVES — trigger: shares `<file>` with W1/T0N |

Same-file serialization rules: `<path>` (Ta→Tb). <Highest-stakes track> starts first.

## Coordinator protocol (verbatim)

<PASTE the protocol block from skills/plan-op/references/collision-waves.md §4 verbatim — do not paraphrase; executors diff it against the source of truth.>

---

### TASK-01: <imperative name> [⚠ review-critical if applicable]
Priority: P<N> · Effort: <S|M|L> · Agent: <role-class> · Depends on: <none|TASK-NN>

**Context.** <Finding IDs + spec §refs + file:line anchors + verified evidence with dates/counts.>

**Exact files to change**
- `<path>` — <precise change, or 'NEW: <summary>'>
- `<path>_test.<ext>` — NEW: <what the tests assert>

**Step-by-step**
1. <concrete action, naming template files to mirror>
N. `{{GATE_CMD}}`.

**Acceptance criteria**
- [ ] <independently testable, grep-checkable where possible>
- [ ] `{{GATE_CMD}}` green.

**Idempotency.** Done if <file exists / grep holds / flag set>. If interrupted: <resume guidance>.

**Rollback.** <Revert path; data implications; rows marked not deleted; dual-write window if store migration.>

---

## Review gates for the coordinator

Line-by-line review mandatory: <⚠ tasks + why>. Standard review: all others. Every PR: `{{GATE_CMD}}` green + the task's acceptance checklist pasted and ticked in the PR description + COMPLETED/REMAINING/BLOCKED counts in the final status comment.
