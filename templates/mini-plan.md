<!-- file: templates/mini-plan.md -->
<!-- version: 0.1.1 -->
<!-- guid: d3a64504-145b-4f84-9dab-69a1c3d9a8bc -->
<!-- last-edited: 2026-07-05 -->
<!--
TEMPLATE mini-plan. Placeholders: {{DATE}} {{SLUG}} {{TITLE}} {{UUID}} {{DOCS_ROOT}} {{GATE_CMD}}. Output: {{DOCS_ROOT}}/plans/{{DATE}}-{{SLUG}}-plan.md. Fill every <slot>; max ONE execution-advice line. When emitting: drop everything above the second file: header.
-->
<!-- file: {{DOCS_ROOT}}/plans/{{DATE}}-{{SLUG}}-plan.md -->
<!-- version: 1.0.0 -->
<!-- guid: {{UUID}} -->
<!-- last-edited: {{DATE}} -->

# {{TITLE}} — Plan

**Goal:** <one sentence: the outcome, not the activity.>

## Affected files

| File | Change |
|---|---|
| `<path>` | <what changes> |

## Ordered steps

1. <step — exact file, function, insertion point; verify anchors with `grep -n "<anchor>" <file>` first>
2. <...>
N. Bump file headers on every touched file; conventional commit; PR; merge per repo policy.

## Test strategy

```bash
{{GATE_CMD}}
```
<plus the specific test(s) proving the new behavior, with exact names.>

## Rollback

<revert path; if any data is touched, the dry-run/flag story.>

**Execution:** <ONE line, e.g. 'single session, one PR' or 'step 3 is a 30-callsite mechanical rename — consider /parallel-sweep'.>
