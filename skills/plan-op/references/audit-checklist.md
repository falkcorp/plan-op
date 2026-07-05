<!-- file: skills/plan-op/references/audit-checklist.md -->
<!-- version: 0.2.0 -->
<!-- guid: e20aa51b-2a69-4874-ad4f-77dc93232760 -->
<!-- last-edited: 2026-07-05 -->

# Mechanical Audit Contract

The exact procedure executed by `agents/plan-auditor.md` (the MECHANICAL AUDIT phase,
before the LAND phase commits) and by `/plan-op-audit` (`commands/plan-op-audit.md`,
re-run weeks later against a moving HEAD). Every check is mechanical — no judgment
calls; a check either passes or it produces a repair item. The audit repeats until
clean; it is never skippable for Tier L.

## 1. ANCHORS

Extract every fenced grep command from the produced docs' `Re-verify` blocks and
Background sections. Run each one at HEAD, exactly as written.

- **FAIL** any grep with zero hits — the anchor no longer resolves; the brief cites a
  location that does not exist.
- **WARN** any grep with >3 hits — ambiguous target; a weak executor may edit the
  wrong site. Repair: tighten the pattern (add function name, package path) until
  hits ≤3, ideally 1.
- Record `command → hit count` for every grep in the report; the counts are the
  evidence, not "anchors OK".
- **FAIL** any brief containing a bare `file:line` citation with no matching re-verify
  grep — scan for `\.(go|ts|py|rs|js|md):\d+` patterns in the brief body; every hit
  must correspond to a grep in the Re-verify block, whether it is an edit target or a
  "copy this / mirror this" reference. Bare reference line numbers drift exactly like
  edit targets (weak-model-proofing.md invariant 2).

## 2. COLLISIONS

Rebuild the `file → [tasks]` matrix from every task's `Exact files` / `Files` list —
from scratch, ignoring the plan's own collision table (that table is under audit).

- **FAIL** if any shared file's tasks sit in the same wave.
- **FAIL** if any shared file is missing from the ⚠️ collision table.
- Cross-check: the wave table and any mermaid graph must agree with the recomputed
  matrix (a collision pair with no `-->` edge is a FAIL — see
  `skills/plan-op/references/collision-waves.md` §5).

## 3. HEADERS

Per produced file:

- 4 header lines present, in the right position: top of file for plain markdown,
  after the shebang for `.sh`, immediately after the closing `---` of frontmatter for
  files that have frontmatter.
- `guid` parses as uuid4 AND is unique across the whole package (duplicate guids are a
  known recurring copy-bug class — check every pair).
- `file:` equals the real repo-relative path of the file it sits in.
- **At planning time** (the MECHANICAL AUDIT phase of a `/plan-op` run):
  `last-edited:` is today (the authoring date) and `version:` is `1.0.0` for newly
  produced files.
- **At re-audit** (`/plan-op-audit`, weeks later): require only that the
  `last-edited:` and `version:` fields are present and well-formed — do NOT require
  today's date or `1.0.0` (repaired files legitimately carry bumped versions and
  older dates). The `file:`-path check applies at both times.

## 4. GATES

- Every `Run:` line is immediately followed by an `Expected:` line. A `Run:` without
  an `Expected:` is unverifiable and FAILS.
- Every brief's How-to-test section contains either commands resolved from
  `{{GATE_CMD}}` or the literal marker `GATE UNDETECTED — replace before dispatch`.
  A fabricated-looking gate command (not from the profile, not the marker) FAILS.

## 5. BRIEF INVARIANTS

Per TASK brief (full contract: `skills/plan-op/references/weak-model-proofing.md`):

- ⛔ START HERE block present with a non-placeholder absolute path.
- Anti-over-suppression test case present wherever a filter/guard/veto/skip/dedupe
  path is added; briefs adding no such path must carry an explicit
  `Anti-over-suppression: N/A` line — one or the other must be present.
- Every acceptance checkbox carries a verification command or grep.
- Commit block present with conventional format and the `{{COMMIT_TRAILER}}` trailer.
- Idempotency/Rollback section present, with the already-done grep.

## 6. SECTIONS

Required-section list per doc type; a missing section FAILS that doc. **This table is
the single authoritative union** — `agents/plan-auditor.md` check 6 defers to it:

| Doc type | Required sections |
|---|---|
| design spec (`templates/design-spec.md`) | Motivation / Goals / Non-goals / Decisions / Components / Milestones / Testing / Rollback |
| TDD plan (`templates/impl-plan-tdd.md`) | agentic-workers blockquote / Goal / Architecture / Spec / File Structure / task loops with Run:/Expected: / Self-Review |
| taskboard (`templates/impl-plan-taskboard.md`) | Companion-to / dependency graph / model-assignments table / wave table / review gates |
| breakdown (`templates/breakdown.md`) | Method / ⚠️ collision table / WS tables / Bucket 2 / Bucket 3 / fan-out strategy |
| TASK brief (`templates/task-brief.md`) | metadata line / ⛔ START HERE / Goal / Background + re-verify block / Step-by-step / How to test / Acceptance criteria / Commit / Idempotency-Rollback |
| workstream README (`templates/workstream-README.md`) | wave table / ground rules |
| workstream orchestration (`templates/workstream-orchestration.md`) | dependency graph / Run-it block |

## 7. REPORT

Emit a single report:

```markdown
| Check | Pass/Fail | Detail |
|---|---|---|
| 1 ANCHORS | FAIL | 2 zero-hit greps (list), 1 WARN >3 hits |
| 2 COLLISIONS | PASS | 3 collision rows, all serialized |
| 3 HEADERS | FAIL | duplicate guid in TASK-04 + TASK-05 |
| 4 GATES | PASS | 14 Run:/Expected: pairs |
| 5 BRIEF INVARIANTS | PASS | 6/6 briefs |
| 6 SECTIONS | PASS | 4 docs |
```

…followed by a numbered **repair list** (one actionable item per failure, naming file
and line). The coordinator fixes the items and re-dispatches the audit; the loop
repeats until every row is PASS.

**`/plan-op-audit` extra duty:** when invoked on an existing package (not at
planning time), additionally report **anchors that drifted since authoring** — greps
that passed at planning time but now hit different lines/counts — so briefs can be
re-anchored before dispatch rather than failing mid-execution.
