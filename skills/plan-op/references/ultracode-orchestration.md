<!-- file: skills/plan-op/references/ultracode-orchestration.md -->
<!-- version: 0.1.1 -->
<!-- guid: 24299702-8104-4391-9dce-9258890d4f74 -->
<!-- last-edited: 2026-07-05 -->

# Ultracode Orchestration — Both Decision Surfaces

Two independent decision surfaces, both codified with NUMERIC triggers so no run-time
judgment is needed. Section A governs agents dispatched **during the planning run
itself**. Section B governs the `Execution mode:` stamps written **inside the produced
plans** for whoever executes them later. Do not conflate the two — a plan can be
authored single-threaded and still recommend `/parallel-sweep` execution, and vice versa.

**Hard ceiling for Section A:** every planning-phase agent is READ-ONLY. Only the
coordinator (the main session) writes files, only inside the plan worktree /
`plan/<slug>` branch created at the start of the GENERATE phase, committed only at
the LAND phase. Any agent prompt that could plausibly cause an edit is a defect.

## Section A — Agents During the Planning Run

### A.1 Trigger table (planning-time fan-out)

| Agent | Dispatch when (ANY row condition) | Skip when | Count / model |
|---|---|---|---|
| repo-scout | idea spans ≥3 packages/subsystems; OR relevant files >15; OR first `/plan-op` run in an unfamiliar repo (no profile file, no trustworthy architecture doc); OR planner has read <20% of the files it must cite | Tier S (always); LSP + a handful of greps answers everything | 2–5 parallel, Sonnet-class, disjoint scopes |
| design-judge panel | BOTH: ≥2 viable architectures survive initial analysis (viability defined below) AND stakes are irreversible (persisted-data migration, prod-state mutation, mass deletion, new subsystem, or user-flagged high-stakes). In practice this fires only at Tier L or on irreversible-migration risk | Tier S/M with no irreversible stakes — paneling those is over-production | 2–3, one lens each, Opus/strong-class, one round only |
| brief-verifier | ALWAYS — one per generated TASK brief, dispatched as a parallel batch after brief generation | No briefs produced (Tier S/M) | 1 per brief, Sonnet-class |
| plan-auditor | ALWAYS for Tier L before commit; Tier M when the plan cites >10 anchors; header lint always | Tier S | 1, mechanical/cheap |

Rules that cut across the table:

- **Viability is operational, not judgment:** an architecture is viable if it satisfies
  every Goal and violates no locked decision. If you can write one sentence per Goal
  for two different designs without contradiction, the panel trigger fires. When the
  panel is skipped, the GATE 2 summary must name every discarded architecture and the
  Goal it failed — making the skip auditable.
- **Skip agents entirely for Tier S.** A mini-plan doc never justifies fan-out latency.
- Below threshold, fan-out costs more latency than it saves — the skip column is as
  binding as the dispatch column.
- Scouts' greps become the briefs' re-verify anchor blocks **verbatim** (provenance
  rule): every anchor cited downstream was resolvable this session, by a recorded command.
- Judge verdicts surface at the spec gate as CONFIRMED/CHALLENGED, never silently
  absorbed. Judges advise, the planner decides, the user approves.
- brief-verifier and plan-auditor catch **disjoint defect classes** (executability vs
  validity). Both run for Tier L; passing one never waives the other.

### A.2 Dispatch prompts (paste into Task, fill the <angle> slots)

**repo-scout** (read-only; tools Read/Grep/Glob only — see `agents/repo-scout.md`):

```text
You are a read-only repo scout. Scope: <one disjoint scope, e.g. "the ingest package
and everything it imports">. Answer exactly one question: <the question this scout
exists to answer>. You MUST NOT edit any file. Record the exact grep command behind
every claim — it is copied verbatim into task briefs' re-verify anchor blocks. Report
as strict JSON with exactly these fields (contract: agents/repo-scout.md):
{"scope": "...", "question": "...", "files": [{"path": "...", "role": "..."}],
"grep_verified_anchors": [{"claim": "...", "file": "...", "line": N,
"grep_cmd": "..."}], "existing_helpers": [{"name": "...", "file": "...",
"signature": "..."}], "conventions": [...], "collision_candidates": [{"file": "...",
"reason": "..."}], "risks": [...], "counts": {...}, "unanswered": [...]}.
No prose outside the JSON.
```

**design-judge** (read-only; see `agents/design-judge.md`):

```text
You are an adversarial design judge. Lens: <correctness | ops-rollback |
simplicity-scope>. Read the draft spec at <spec path>. For each Decision, return
CONFIRMED (with the strongest surviving objection) or CHALLENGED (with the concrete
failure scenario and the alternative you would lock instead). One round; no redesign;
no edits. Judge only through your lens.
```

**brief-verifier** (see `agents/brief-verifier.md`):

```text
You are role-playing a cold, weak coding model with NO context beyond this one file.
Read the brief at <brief path>. Walk it as if executing: could you complete every step
using only the text in front of you? FAIL the brief on any FATAL item of the fail
checklist in skills/plan-op/references/weak-model-proofing.md (missing/wrong START
HERE path, no re-verify greps, line numbers without anchors, acceptance boxes not
independently checkable, missing commit trailer, no anti-over-suppression test where
a filter/guard/veto/skip/dedupe path is added and no explicit "Anti-over-suppression:
N/A" line otherwise). Report PASS or FAIL + the exact failing items. Do not fix
anything.
```

**plan-auditor** (read-only + Bash(grep,git); see `agents/plan-auditor.md`):

```text
You are a mechanical plan auditor. Package dir: <package dir>. Execute the checklist
in skills/plan-op/references/audit-checklist.md exactly: run every re-verify grep at
HEAD, recompute the file→tasks collision matrix from the Exact-files lists, lint every
header/guid/section, verify every Run: has an Expected:. Report the |Check|Pass/Fail|
Detail| table plus a repair list. Do not fix anything.
```

## Section B — Execution-Mode Stamps Inside Produced Plans

Every Tier L breakdown gets an `Execution mode:` stamp **per workstream and per
phase/wave**, citing verbatim the numeric trigger it satisfied — executors must never
re-derive the decision. Format is defined in
`skills/plan-op/references/collision-waves.md` §3.

### B.1 Stamp table

| Stamp | Stamp when | Additional conjunction (ALL must hold) |
|---|---|---|
| `/parallel-sweep (or equivalent coordinator workflow)` | wave has ≥3 mechanically-similar tasks with a clear pattern; OR one mechanical change touches ≥20 similar callsites across ≥3 files | collision matrix shows disjoint files within the wave; every task has a Bucket-1-quality self-contained brief; the gate is a local per-worktree command. The plan names the exact invocation: which TASK-NNs per wave |
| `SERIAL WAVES (coordinator-driven)` | brief-able tasks share files — the collision-table row IS the justification | wave N+1 starts only after wave N's PR merges to `origin/{{DEFAULT_BRANCH}}` and all sibling worktrees rebase; the plan embeds the coordinator-owns-git paste block from collision-waves.md, including the conflict ladder: clean rebase → conflict-resolver subagent (Sonnet-class, 1–3 small files) → file-copy cherry-pick → rebase_blocked + human |
| `SINGLE-AGENT (strong model)` | task is judgment work: design-adjacent, schema/migration semantics, irreversible writes, conflict-prone hot paths; OR fewer than 3 similar tasks and fewer than 20 similar callsites (single-executor TDD plan is the default below the parallel thresholds) | judgment tasks are NEVER parallelized and NEVER handed to a weak tier regardless of brief quality; ⚠ review-critical tasks additionally require coordinator line-by-line review before merge |
| `NOT AGENT WORK` | Bucket 2 (needs a design/brainstorm session first) or Bucket 3 (operational/prod-verification, no code deliverable) | Bucket 2 items go in the needs-design table, never into briefs |

### B.2 Model-tier rubric (role names, never model IDs)

Tiers resolve from the profile's `model_tiers` so plans never fossilize model IDs:

| Role | Assign for |
|---|---|
| Haiku-class | truly mechanical; mirrors existing code; read-and-serialize |
| Sonnet-class | logic, schema, hot paths, migration semantics, external side effects |
| Opus/strong-class | irreversible stakes, cross-cutting judgment, conflict resolution |

- Every task row carries a **one-line Why-tier** ("mechanical mirror of existing
  handler" / "touches migration semantics"). A tier without a Why-tier fails audit.
- Expected split across Bucket 1: roughly **1/3 Haiku-class : 2/3 Sonnet-class**
  (house data). A breakdown that is 90% Haiku-class is under-tiered — note the
  deviation in the fan-out cost section or fix it.

### B.3 Ordering and restraint

- **Cheapest-first wave ordering:** independent, different-file tasks form wave 1 for
  maximum parallelism; same-file tasks serialize into later waves (algorithm in
  collision-waves.md §1).
- **Never fan out:** design decisions, schema/migration semantics, irreversible data
  writes, conflict-prone hot-path edits, anything in Bucket 2 or Bucket 3.
- **Tier S/M plans get at most ONE execution-advice line** ("single session, one PR"
  or "consider /parallel-sweep for step 4's 30-callsite rename"). No orchestration
  package, no wave tables, no stamps below Tier L.

## Section C — Anti-Patterns (verbatim callouts)

> **Forcing Bucket-2 design work into weak-model briefs produces the opposite of good
> results.** A brief cannot substitute for the design session; the executor will
> confidently implement the wrong thing. Bucket 2 stays `NOT AGENT WORK` until a spec
> exists.

> **Fanning out below threshold costs more latency than it saves.** Two scouts for a
> 5-file idea, or a sweep for 2 tasks, is pure overhead. The skip rules in A.1 and the
> ≥3-task / ≥20-callsite floors in B.1 are binding, not advisory.

> **Judgment tasks are never parallelized, regardless of brief quality.** A perfect
> brief does not turn a migration-semantics decision into mechanical work. Tier and
> execution mode are set by the task's nature, not by how well it is written up.
