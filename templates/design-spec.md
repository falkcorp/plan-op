<!-- file: templates/design-spec.md -->
<!-- version: 0.1.1 -->
<!-- guid: 452565f7-a038-4706-8c72-ea912d16c1e9 -->
<!-- last-edited: 2026-07-05 -->
<!--
TEMPLATE design-spec. Placeholders: {{DATE}} {{TOPIC_KEBAB}} {{TOPIC_TITLE}} {{UUID}} {{DOCS_ROOT}} {{PARENT_TASK_ID}}. Output: {{DOCS_ROOT}}/specs/{{DATE}}-{{TOPIC_KEBAB}}-design.md. Status/Scope/Parent-task block is OPTIONAL — emit only lines you can fill truthfully. Code blocks are NORMATIVE: complete types with tags, real signatures, no pseudocode. In non-Go repos switch code fences to the detected language; structure unchanged. When emitting: drop everything above the second file: header.
-->
<!-- file: {{DOCS_ROOT}}/specs/{{DATE}}-{{TOPIC_KEBAB}}-design.md -->
<!-- version: 1.0.0 -->
<!-- guid: {{UUID}} -->
<!-- last-edited: {{DATE}} -->

# {{TOPIC_TITLE}} — Design Spec

**Status:** Draft <!-- flip to: Approved — ready for implementation planning, at Gate 2 -->
**Scope:** <layer/language touched; explicit follow-ups>
**Parent task:** {{PARENT_TASK_ID}} <!-- omit line if none -->

---

## Motivation

<Concrete symptoms with evidence: file paths, PR numbers, observed counts, incidents. Before/after comparison tables where data exists on both sides.>

**Goal:** <one-sentence outcome.>

## Goals

- <capability the design must deliver>

## Non-goals (v1)

- <out-of-scope item> — deferred.

## Decisions (locked during design)

1. **<Decision topic>:** <the choice, with the losing alternative named>.

## Data model

```go
// <full type definitions with json/mapstructure tags and inline comments>
```

### Persistence

- `<keyspace>:<subject>:<...>` → `{<value shape>}`

## Components

### C1. <Component name> (`<pkg>/<file>`)

<Mechanism, real function signatures, fail-open vs fail-closed semantics per error path, defaults in bold.>

### C2. <...> (`<file>`)

## Migration / integration

<How existing callers move over; Before:/After: code pairs for mechanical changes; note which exact IDs get pinned during implementation.>

## Milestones

- **M1 — <name>.** <scope; 'additive — no existing behavior changes'.>
- **Mn — <the ONE behavior-changing milestone>.** Gated by `<FlagName>` (default **off**); validate carefully before enabling.

Each milestone is independently shippable and additive until Mn.

## Files modified

| File | Change |
|---|---|
| `<path>` | <what changes> |

## Testing

| Test | Asserts |
|---|---|
| `Test<ExactName>` | <happy / edge / fail-closed cases> |

## Rollback

<Which milestones stay dormant until opt-in; the flag gating the one behavior change; how to revert instantly.>

## Open questions (resolved — recorded for the plan)

1. ~~<question>~~ → <locked answer>.
