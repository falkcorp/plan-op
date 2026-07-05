<!-- file: templates/task-brief.md -->
<!-- version: 0.2.0 -->
<!-- guid: 7ca5eed1-cbad-4829-86b4-575716881c9e -->
<!-- last-edited: 2026-07-05 -->
<!--
TEMPLATE task-brief. Placeholders: {{DATE}} {{UUID}} {{DOCS_ROOT}} {{WS}} {{NN}} {{SLUG}} {{TITLE}} {{SRC_ID}} {{REPO_ABS_PATH}} {{GATE_CMD}} {{COMMIT_TRAILER}} {{DEFAULT_BRANCH}} {{POLARITY}}. Output: {{DOCS_ROOT}}/agent-tasks/{{WS}}/TASK-{{NN}}-{{SLUG}}.md. Must be executable by a cold weak model with ZERO other context — protocol inline, never linked-only. If no gate detected, How-to-test carries the literal 'GATE UNDETECTED — replace before dispatch'. NO bare line numbers: every cited file:line (edit target OR "copy this" reference) gets a re-verify grep. {{POLARITY}} (additive | removal | transform) drives the Idempotency-check direction (see the switch at the bottom). When emitting: drop everything above the second file: header.
-->
<!-- file: {{DOCS_ROOT}}/agent-tasks/{{WS}}/TASK-{{NN}}-{{SLUG}}.md -->
<!-- version: 1.0.0 -->
<!-- guid: {{UUID}} -->
<!-- last-edited: {{DATE}} -->

# TASK-{{NN}} — {{TITLE}} ({{SRC_ID}})

**Priority:** P<0-3> · **Effort:** <S|M|L> · **Recommended subagent:** <Haiku-class|Sonnet-class> · <capability> subagent · **Why:** <one-line tier justification> · **Depends on:** <none|TASK-NN>

## ⛔ START HERE (do this first, exactly)

```bash
REPO={{REPO_ABS_PATH}}   # adjust to your clone
git -C "$REPO" fetch origin
git -C "$REPO" worktree add "$REPO/.worktrees/{{WS}}-{{SLUG}}" -b agent/{{WS}}-{{SLUG}} origin/{{DEFAULT_BRANCH}}
cd "$REPO/.worktrees/{{WS}}-{{SLUG}}"
git rebase origin/{{DEFAULT_BRANCH}}
```

## Goal

<One paragraph: exact outcome. Name existing helpers/constants to REUSE — do not invent new constants or duplicate logic.>

## Background (verify before editing)

- <Fact: `funcName` in `<file>` currently does X; it does NOT do Y even though Z exists at <anchor>.>
- <Type/semantics note, e.g. field is `*int` (seconds); treat nil/<=0 as "unknown", not disqualifying.>

- **Re-verify these anchors before editing** — line numbers drift:
  ```bash
  grep -n "<anchor1>\|<anchor2>" <file>
  ```

## Step-by-step

1. Open `<file>`, locate `<function>` (use the grep above — never trust line numbers from this brief).
2. <Exact edit: what, WHERE relative to existing code, log fields, return values.>
3. Keep the change purely additive — do not touch <adjacent checks>, do not change signatures.
4. Add/extend tests covering: <negative case A>, <negative case B>, and the positive case proving the happy path still works (no over-suppression).
   <!-- If this task adds NO filter/guard/veto/skip/dedupe path, replace the over-suppression parts of step 4 and the acceptance criterion below with the single line: Anti-over-suppression: N/A -->
5. Bump the file header (version + last-edited) on every file you touch; keep existing guids.

## How to test

```bash
{{GATE_CMD}}
```

## Acceptance criteria

- [ ] <behavioral criterion — verify with `<command or grep>`>
- [ ] <no-over-suppression criterion: happy path still works — or the literal line `Anti-over-suppression: N/A` when the task adds no filter/guard/veto/skip/dedupe path>
- [ ] Tests green; vet/lint clean.
- [ ] File headers bumped on every changed file.

## Commit message

```
<type>(<scope>): <summary> ({{SRC_ID}})

<Body: why the change was needed and why this location protects all callers.>

{{COMMIT_TRAILER}}
```

<!-- {{MODE: standalone|workstream}} switch — the generator emits EXACTLY ONE of the two variants below, never both. standalone = brief not part of a workstream package; workstream = any brief in a workstream package. -->

<!-- Variant A — MODE=standalone ONLY: -->
## PR + merge

```bash
git push -u origin agent/{{WS}}-{{SLUG}}
gh pr create --fill
gh pr merge <number> --rebase
```

<!-- Variant B — MODE=workstream ONLY: -->
## Done

STOP — report done with exact counts; the coordinator owns push/PR/merge.

## Idempotency / Rollback

<!-- {{POLARITY}} switch — the generator emits EXACTLY ONE of the three lines below, matching the task's polarity. The already-done grep MUST point the right direction, or it can never confirm completion (see weak-model-proofing.md invariant 10). -->

<!-- Variant A — POLARITY=additive (adds a guard/pool/field): grep for PRESENCE of the new thing. -->
If `grep -n "<new-symbol/anchor>" <file>` hits, this task is already applied — run the acceptance checks instead of re-applying. Rollback = revert the commit; <what pre-existing behavior remains untouched>.

<!-- Variant B — POLARITY=removal (deletes a function/file/call site): grep for ABSENCE of the old thing. -->
If `! test -f <deleted-file>` AND `grep -rn "<removed-symbol>" --include=*.<ext> .` returns 0 hits, the removal is already done — run acceptance instead. Rollback = revert the commit to restore <the file + its call site>; no data or schema is touched.

<!-- Variant C — POLARITY=transform/move (relocates a helper, splits a loop): grep for the symbol at its NEW location + absence at the old. -->
If `grep -n "<symbol>" <new-location>` hits AND `grep -n "<symbol>" <old-location>` returns 0, the move is already done — run acceptance instead. Rollback = revert the commit; <pre-existing behavior at the old site is restored>.
