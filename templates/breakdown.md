<!-- file: templates/breakdown.md -->
<!-- version: 0.1.1 -->
<!-- guid: c37ca082-66b5-4800-a421-3681f9b7f13e -->
<!-- last-edited: 2026-07-05 -->
<!--
TEMPLATE breakdown. Placeholders: {{DATE}} {{UUID}} {{DOCS_ROOT}}. Output: {{DOCS_ROOT}}/agent-tasks/BREAKDOWN-{{DATE}}.md. Collision table ALWAYS precedes workstream tables. Only Bucket 1 becomes briefs. When emitting: drop everything above the second file: header.
-->
<!-- file: {{DOCS_ROOT}}/agent-tasks/BREAKDOWN-{{DATE}}.md -->
<!-- version: 1.0.0 -->
<!-- guid: {{UUID}} -->
<!-- last-edited: {{DATE}} -->

# Agent-Task Breakdown & Fan-Out Plan — {{DATE}}

This document turns the approved plan into **weak-model-proof agent briefs** plus a cost/efficiency strategy for fanning them out. See [`ORCHESTRATION.md`](ORCHESTRATION.md) (coordinator + workers, dependency waves).

## Method

Every task was verified against the current codebase, then sorted into three buckets. **Only Bucket 1 becomes agent briefs** — forcing design-heavy or prod-verification items into weak-model briefs produces the opposite of "excellent results."

---

## Bucket 1 — Authored as agent briefs (localized / mechanical / well-specced)

### ⚠️ Same-file collision rule (drives wave ordering)

| Shared file | Tasks that touch it | Resolution |
|-------------|---------------------|------------|
| `<path>` | WS1/T01, WS1/T02 | serialize: wave1=T01, wave2=T02 |

### WS-1 — <workstream-slug> (<backend|frontend|tooling>) · maps to <source ids>

| Task | TODO id | Title | Tier | Why tier | Wave |
|------|---------|-------|------|----------|------|
| T01 | <id> | <title> | **Sonnet-class** | <one-line logic/risk justification> | 1 |
| T02 | <id> | <title> | **Haiku-class** | <mechanical / mirrors existing code> | 2 |

Execution mode: <stamp> — trigger: <threshold satisfied>.

> <Optional: do-not-touch markers, deferral gates.>

### Coordinator protocol (verbatim)

<PASTE the protocol block from skills/plan-op/references/collision-waves.md §4 verbatim — do not paraphrase; executors diff it against the source of truth.>

---

## Bucket 2 — NOT briefs: needs brainstorm/design first

| Item | Why it needs design first |
|------|---------------------------|
| <id> | <new subsystem / blocked decision / research> |

---

## Bucket 3 — NOT tasks: operational / prod-verification (no code deliverable)

<id-1> · <id-2>.

---

## Archived (already shipped)

| Workstream | Status | Note |
|------------|--------|------|
| `<slug>/` | ✅ all N shipped | <residuals carried into WS-X/TNN> |

---

## Cost / efficiency strategy (fan-out)

- **Tier split:** Haiku-class for mechanical edits; Sonnet-class for logic/schema/risk. ~1/3 : 2/3 expected across Bucket 1.
- **Coordinator owns git/gh:** workers stay in their worktree and report done; only the coordinator merges + rebases siblings.
- **Waves respect the collision table** — never co-schedule two tasks touching the same file.
- **Cheapest-first within a workstream:** independent different-file tasks are wave 1; same-file tasks serialize after.
- **Known CI noise:** <named flaky checks, if any> — until fixed, each worker's gate is its own changed packages passing locally, not full CI.
