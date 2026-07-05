<!-- file: templates/workstream-README.md -->
<!-- version: 0.1.1 -->
<!-- guid: 4918a121-a6b0-47d9-9349-0e09a30fdd6c -->
<!-- last-edited: 2026-07-05 -->
<!--
TEMPLATE workstream-README. Placeholders: {{DATE}} {{UUID}} {{DOCS_ROOT}} {{WS}} {{WS_TITLE}} {{GATE_CMD}}. Output: {{DOCS_ROOT}}/agent-tasks/{{WS}}/README.md. When emitting: drop everything above the second file: header.
-->
<!-- file: {{DOCS_ROOT}}/agent-tasks/{{WS}}/README.md -->
<!-- version: 1.0.0 -->
<!-- guid: {{UUID}} -->
<!-- last-edited: {{DATE}} -->

# Workstream — {{WS_TITLE}}

<1-2 sentence scope: what these tasks accomplish together.> From <source-id-1> and <source-id-2>.

| Task | TODO id | Title | Priority | Effort | Tier | Wave |
|------|---------|-------|----------|--------|------|------|
| TASK-01 | <id> | <short title> | P1 | M | Sonnet-class | 1 |
| TASK-02 | <id> | <short title> | P2 | S | Haiku-class | 2 |

## Ground rules

- <Language/dir scope.>
- Build + test gate for every task in this workstream:
  ```bash
  {{GATE_CMD}}
  ```
- **Verify every file:line anchor with `grep` before editing** — line numbers in each brief are a starting point, not a guarantee.

## Collision / wave note

**TASK-01 and TASK-02 both edit `<shared file>`.** They MUST run in different waves (TASK-02 serialized after TASK-01 merges) — running them in parallel would produce a same-file merge conflict on every rebase cycle. <Independent tasks> touch disjoint files and run in wave 1 concurrently.

See [ORCHESTRATION.md](../ORCHESTRATION.md) (one level up) for the coordinator + worker protocol.
