<!-- file: templates/impl-plan-tdd.md -->
<!-- version: 0.1.1 -->
<!-- guid: d65368be-d674-4d7d-b589-ebc2348a1695 -->
<!-- last-edited: 2026-07-05 -->
<!--
TEMPLATE impl-plan-tdd. Placeholders: {{DATE}} {{TOPIC_KEBAB}} {{TOPIC_TITLE}} {{UUID}} {{DOCS_ROOT}} {{GATE_CMD}} {{COMMIT_TRAILER}} {{DEFAULT_BRANCH}}. Output: {{DOCS_ROOT}}/plans/{{DATE}}-{{TOPIC_KEBAB}}.md. ALL code blocks complete and compilable (Self-Review includes a placeholder scan). '> NOTE:' blocks are for identifier-verification reminders ONLY, never unwritten code. Every Run: has an Expected:. In non-Go repos swap commands/fences to the detected language; the 5-step loop is unchanged. When emitting: drop everything above the second file: header.
-->
<!-- file: {{DOCS_ROOT}}/plans/{{DATE}}-{{TOPIC_KEBAB}}.md -->
<!-- version: 1.0.0 -->
<!-- guid: {{UUID}} -->
<!-- last-edited: {{DATE}} -->

# {{TOPIC_TITLE}} Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** <one sentence.>

**Architecture:** <2–5 sentences: milestones, what each adds, safety posture — additive, dry-run by default, wave-per-PR.>

**Tech Stack:** <exact versions and key packages.>

**Spec:** `{{DOCS_ROOT}}/specs/{{DATE}}-{{TOPIC_KEBAB}}-design.md`. This plan covers <milestone/IDs covered>. <Deferred IDs> are a follow-up plan.

---

## File Structure

| File | Responsibility | New/Modify |
|---|---|---|
| `<path>` | <one line> | Create |

**Boundaries:** <package purity, import-cycle rules, side-effect ownership.>

---

## Milestone A — <name>

**Why:** <root cause + evidence with counts and file:line anchors.>

### Task 1: <name>

**Files:**
- Modify: `<path>` (<anchor: 'add near X, line ~N — re-verify'>)
- Test: `<path>_test.<ext>`

Re-verify these anchors (mandatory — line numbers drift):

```bash
grep -n "<anchor1>\|<anchor2>" <path>
```

- [ ] **Step 1: Write the failing test**

```go
<COMPLETE test code>
```

- [ ] **Step 2: Run test to verify it fails**

Run: `go test ./<pkg>/ -run <TestName> -v`
Expected: FAIL — <exact expected failure>

- [ ] **Step 3: Write minimal implementation**

```go
<COMPLETE implementation; new files start with the 4-line header comment>
```

- [ ] **Step 4: Run test to verify it passes**

Run: `go test ./<pkg>/ -run <TestName> -v`
Expected: PASS. Then full package: `go test ./<pkg>/...` — PASS.

- [ ] **Step 5: Commit**

```bash
git add <explicit files>
git commit -m "<type>(<scope>): <description>

{{COMMIT_TRAILER}}"
```

> NOTE: <identifier-verification reminder with file:line of the authoritative usage.>

---

## Task <final>: Full verification + format/vet

- [ ] Run: `gofmt -l <dirs> && go vet ./<pkgs>/...` — Expected: clean.
- [ ] Run: `{{GATE_CMD}}` — Expected: PASS.
- [ ] Commit any format fixes.

---

## Deployment / runtime validation (after merge)

1. <deploy step per repo convention.>
2. Dry-run <op> → read counts → approve → apply=true → confirm <observable change>.

---

## Self-Review

**Spec coverage:** <spec item → Task N ✓ map; deferred IDs stated.>
**Placeholder scan:** All code steps contain complete code; `> NOTE:` blocks flag identifier confirmations only.
**Type consistency:** <trace shared types across producing/consuming tasks.>
**Known follow-up:** <list.>
