<!-- file: templates/roadmap.md -->
<!-- version: 0.1.1 -->
<!-- guid: ebc9ecd6-4d58-4d28-8b0a-755b20bc77ed -->
<!-- last-edited: 2026-07-05 -->
<!--
TEMPLATE roadmap. Placeholders: {{DATE}} {{UUID}} {{DOCS_ROOT}} {{INITIATIVE}} {{INITIATIVE_TITLE}}. Output: {{DOCS_ROOT}}/{{INITIATIVE}}/00-ROADMAP.md. Rank 0/1/2 = impact × effort (NOT P0-P3). Terminology: plan-op "Tier S/M/L" = plan right-sizing; roadmap "Rank" = impact×effort ordering; "model tier" = Haiku/Sonnet/Opus-class — three distinct axes, never interchangeable. Items must cite finding/task IDs traceable to detail docs; the roadmap is an index, detail lives in linked docs. When emitting: drop everything above the second file: header.
-->
<!-- file: {{DOCS_ROOT}}/{{INITIATIVE}}/00-ROADMAP.md -->
<!-- version: 1.0.0 -->
<!-- guid: {{UUID}} -->
<!-- last-edited: {{DATE}} -->

# {{INITIATIVE_TITLE}} — Roadmap ({{DATE}})

<1-paragraph provenance: how findings were produced, verification applied, ranking basis (impact × effort). All findings cite file:line.>

Detail docs (full detail lives there, not here):

| Doc | Scope | Items |
|-----|-------|-------|
| [<child-doc>.md](<child-doc>.md) | <scope> | <count> |

## Headline conclusions

1. **<Bold takeaway>.** <Detail with IDs (XXX-1/YYY-2).>

## Rank 0 — Do immediately (high impact, low effort)

| # | Item | IDs | Why now |
|---|------|-----|---------|
| 1 | <item> | <IDs> | <urgency> |

## Rank 1 — Next (high impact, medium effort)

| # | Item | IDs | Notes |
|---|------|-----|-------|
| 9 | **<item>** | <IDs> | <sequencing inline, e.g. 'gated on 10–12'> |

## Rank 2 — Later (medium impact or high effort)

- **<Item>** — <one-line scope + rationale> (<IDs>).

## Deferred-work verdicts

| Item | Verdict |
|------|---------|
| <item> | **Kill / Defer / Do** — <one-line reason> |

## What was explicitly validated (don't re-fix)

- <thing verified done, with IDs/PR numbers>.
