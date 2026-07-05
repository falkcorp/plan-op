<!-- file: skills/plan-op/references/weak-model-proofing.md -->
<!-- version: 0.2.0 -->
<!-- guid: 0015e892-3e9f-4c48-ae88-b86bd5247329 -->
<!-- last-edited: 2026-07-05 -->

# Weak-Model Proofing — The 10 Brief Invariants

The contract every generated TASK brief must satisfy. Shared by the generator (the
GENERATE phase, filling `templates/task-brief.md`) and by `agents/brief-verifier.md`,
which fails any brief violating the fatal subset of the checklist at the bottom. The
test for every invariant: **could a
cold, weak model with NOTHING but this one file complete the task correctly?**

## 1. Fully self-contained

Weak models don't follow links. Every critical protocol — worktree setup, gate command,
commit format, review rules — is repeated INLINE in the brief, never only referenced.
A pointer may appear *in addition to* the inline text, never instead of it.

- **BAD:** `Follow the worktree protocol in ORCHESTRATION.md before starting.`
- **GOOD:** the full ⛔ START HERE bash block inline, plus `(protocol also in
  docs/agent-tasks/ORCHESTRATION.md — the inline block above is authoritative for
  this task)`.

## 2. ⛔ START HERE worktree block

The brief opens (after metadata) with a literal, runnable bash block using the repo's
real absolute path `{{REPO_ABS_PATH}}`, with an `# adjust to your clone` comment. An
executor that skips this edits the primary checkout — the single worst failure mode.

- **BAD:** `cd <your-repo> && git worktree add ...`
- **GOOD:**

  ```bash
  # ⛔ START HERE — do not touch code before this block succeeds
  cd {{REPO_ABS_PATH}}   # adjust to your clone
  git fetch origin
  git worktree add .worktrees/task-07-cache-guard -b task-07-cache-guard origin/{{DEFAULT_BRANCH}}
  cd .worktrees/task-07-cache-guard
  ```

## 3. Every line number gets a re-verify grep — no bare line numbers, anywhere

Line numbers drift — they are a starting point, not a guarantee. **Every** cited
`file:line` is paired with a grep (run at planning time, provenance rule) that the
executor re-runs before editing. This is universal: it applies to the edit target
AND to illustrative references you tell the executor to "copy verbatim" or "mirror"
— a copy-from source drifts exactly like an edit target, and a weak model told to
copy line 118 has no way to re-find it if the file changed. Zero-hit at execution
time means STOP and report.

Two ways to comply, both fine: anchor the line with a grep, or drop the line number
entirely and cite by symbol name + grep (usually better for references — the symbol
survives drift, the line number doesn't).

- **BAD:** `Add the guard at internal/cache/warm.go:277.`
- **BAD:** `Copy the invocation shape from internal/plugins/acoustid/backfill.go:118.` (a bare reference line number — no grep)
- **GOOD:**

  ```bash
  # Re-verify these anchors — line numbers drift:
  grep -n "func preloadAll" internal/cache/warm.go              # edit target, ~line 277, 1 hit
  grep -n "registry.RunItems" internal/plugins/acoustid/backfill.go   # copy-from source, >=1 hit
  ```

## 4. Reuse-don't-invent

Weak models invent parallel helpers and duplicate constants when not told exactly what
exists. Name the existing helpers, constants, and error types to use — exactly — and
forbid creating new ones for concepts that already have a name.

- **BAD:** `Add a retry helper for the fetch.`
- **GOOD:** `Use the existing retryWithBackoff (internal/util/retry.go — verify:
  grep -n "func retryWithBackoff" internal/util/retry.go). Do NOT write a new retry
  loop or add a new MaxRetries constant; use util.DefaultMaxRetries.`

## 5. Purely-additive framing

Unscoped briefs invite drive-by refactors that break siblings' rebases. Frame the
change as additive: forbid touching adjacent code, reordering imports beyond the
formatter, or changing signatures — unless the task IS the signature change, in which
case say so and list every call site.

- **BAD:** `Clean up the handler while you're in there.`
- **GOOD:** `Purely additive: add the new case to the switch. Do not modify existing
  cases, do not rename variables, do not change the function signature.`

## 6. Edge-case semantics spelled out twice

Weak models resolve ambiguity by guessing, and they guess destructively. Spell out
nil/unknown/missing semantics — conservative default, non-disqualifying — in BOTH the
Step-by-step AND the Acceptance criteria, so the guess is impossible and the check
catches it anyway.

- **BAD:** `Skip invalid entries.`
- **GOOD:** Step: `If duration is nil or 0, treat as UNKNOWN — do NOT disqualify the
  pair; fall through to the next check.` Acceptance: `[ ] nil-duration pair is still
  emitted as a candidate (test name: TestPairNilDurationNotDisqualified).`

## 7. Anti-over-suppression test case (conditional, mechanical)

Filters and guards fail silently in the over-blocking direction: everything passes the
gate because nothing gets through it. Every brief that adds a filter, guard, veto,
skip, or dedupe path includes a test proving the HAPPY PATH still survives. A brief
that adds no such path must state `Anti-over-suppression: N/A` explicitly, so the
check stays mechanical — presence of one line or the other, never a judgment call.

- **BAD:** tests only assert that bad input is rejected.
- **GOOD:** `[ ] TestValidPairStillMatches — a known-good pair from the fixtures still
  produces a match with the new guard active (anti-over-suppression).`

## 8. Acceptance criteria independently checkable

"Works correctly" cannot be verified by a coordinator who didn't do the work. Every
checkbox carries a command or grep whose output decides it, and the list always
includes "tests green" ({{GATE_CMD}}) and "file headers bumped".

- **BAD:** `[ ] Caching behaves correctly.`
- **GOOD:**

  ```markdown
  - [ ] `{{GATE_CMD}}` exits 0
  - [ ] `grep -c "preloadGuard" internal/cache/warm.go` returns 2 (declaration + call)
  - [ ] version header bumped in every touched file (`grep -n "last-edited: " <file>` shows today)
  ```

## 9. Model tier + capability role in the metadata line, with Why-tier

The metadata middot line carries `Priority · Effort · Recommended subagent tier ·
capability role · Depends on`, and a one-line Why-tier. Tier without a reason gets
silently "upgraded" or "downgraded" by whoever dispatches; the reason pins it.
Rubric: `skills/plan-op/references/ultracode-orchestration.md` §B.2.

- **BAD:** `Priority: high · Effort: 2h`
- **GOOD:** `Priority: P1 · Effort: S · Tier: Haiku-class (mechanical mirror of the
  existing sqlite handler) · Role: read-and-serialize · Depends on: TASK-03`

## 10. Idempotency / Rollback — check direction matches task polarity

Briefs get re-dispatched after partial runs. Every brief ends with a grep-based
already-done check (run it first; if it hits, the task may be complete — verify
acceptance instead of re-applying) and a rollback statement saying what `git revert`
leaves intact.

**The already-done grep must point the right direction for the task's polarity** —
this is where an additive template silently breaks a non-additive task:

- **additive** (add a guard, a pool, a field): grep for the NEW thing's *presence*.
  Done = the grep hits.
- **removal** (delete a function/file, drop a call site): grep for the old thing's
  *absence* (and any replacement's presence). Done = the grep does NOT hit. A
  removal task that greps for the thing it removes reads "done" the moment it runs
  and "not done" after it succeeds — backwards, and a guaranteed defect.
- **transform / move** (relocate a helper, split a loop): grep for the symbol at its
  NEW location + absence at the old.

- **BAD (additive):** (section absent)
- **BAD (removal):** `Idempotency: grep -n "backfillAcoustIDs" internal/server/acoustid_backfill.go` — the task deletes that file, so this can never confirm completion.
- **GOOD (additive):** `Idempotency: grep -n "preloadGuard" internal/cache/warm.go — if this hits, the change is already applied; run the acceptance checks instead. Rollback: revert the single commit; no data or schema is touched, siblings unaffected.`
- **GOOD (removal):** `Idempotency: ! test -f internal/server/acoustid_backfill.go && ! grep -rq "s.backfillAcoustIDs(" --include=*.go . — if both hold, the removal is already done; run acceptance instead. Rollback: revert the single commit to restore the file + its call site.`

## Brief-verifier fail checklist

The agent (`agents/brief-verifier.md`) enforces the FATAL subset of this checklist —
items 3, 4, 5, 6, and 9 below are advisory: the generator and coordinator check them,
and the verifier may flag them `(advisory)`, but they do not independently fail a
brief. A brief FAILS verification if ANY fatal item hits:

1. [ ] ⛔ START HERE block missing, or its path is a placeholder / wrong repo
2. [ ] no re-verify grep block, or ANY cited `file:line` — edit target OR "copy-from"/"mirror" reference — lacks an anchor grep (no bare line numbers anywhere)
3. [ ] critical protocol only linked, not inline (invariant 1) — *advisory*
4. [ ] existing helpers/constants not named where reuse is expected (invariant 4) — *advisory*
5. [ ] scope not framed additively and not an explicit signature-change task (invariant 5) — *advisory*
6. [ ] edge-case semantics absent from Step-by-step or from Acceptance (invariant 6) — *advisory*
7. [ ] no anti-over-suppression test case where a filter/guard/veto/skip/dedupe path
       is added, and no explicit `Anti-over-suppression: N/A` line otherwise (invariant 7)
8. [ ] any acceptance checkbox not independently checkable; or "tests green" /
       "headers bumped" missing (invariant 8)
9. [ ] metadata line missing tier, capability role, or the one-line Why-tier (invariant 9) — *advisory*
10. [ ] Idempotency/Rollback section missing or lacking the already-done grep; OR the already-done grep points the wrong direction for the task's polarity (a removal task that greps for the presence of what it removes) (invariant 10)
11. [ ] commit block missing the conventional format or `{{COMMIT_TRAILER}}`
12. [ ] gate command unresolved without the literal `GATE UNDETECTED — replace before
        dispatch` marker

## Paste preamble

Prefix every dispatched brief with exactly this text (also emitted in the CLOSE-phase
handoff report):

> You are an autonomous coding agent. Execute this task exactly. Do not skip the
> START HERE setup. Stop and report if any acceptance criterion fails.
