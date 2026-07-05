<!-- file: skills/plan-op/references/collision-waves.md -->
<!-- version: 0.1.1 -->
<!-- guid: 6a555b12-90f3-4ea5-a457-be95247b86fb -->
<!-- last-edited: 2026-07-05 -->

# Collision Matrix, Wave Derivation, and Protocol Text

How to turn a task list into a conflict-free execution schedule, and the exact protocol
text generated docs embed. Read when a Tier L plan has ≥2 tasks. The auditor recomputes
everything here independently (`skills/plan-op/references/audit-checklist.md` §2).

## 1. Algorithm

1. **Parse** every task's `Exact files` list into a map `file → [tasks that touch it]`.
   Every file with ≥2 tasks is a **collision row**.
2. **Constraint:** collision pairs must land in different waves. The later task starts
   only after the earlier task's PR merges to `origin/{{DEFAULT_BRANCH}}` and all
   sibling worktrees rebase.
3. **Wave assignment:** topological sort by `Depends on`, then place tasks in
   `TASK-NN` order: **a task is placed in the earliest wave where it collides with
   nothing already placed** (and no earlier than any wave containing a task it
   depends on). Cheapest-first parallelism — maximize wave 1 width; same-file tasks
   serialize after.
4. The matrix is **COMPUTED from the lists, never eyeballed**, and re-verified by
   plan-auditor before commit. If a task's file list changes during drafting, recompute
   from scratch — stale matrices are how two agents end up rebasing each other's
   half-merged edits.

Worked example: T01{a.go, b.go}, T02{b.go, c.go}, T03{d.go}, T04{c.go} →
collision rows: `b.go: T01,T02` and `c.go: T02,T04` → waves: W1 = T01+T03+T04
(T04 collides only with T02, which is not in W1 — earliest-possible placement),
W2 = T02 (after W1 merges: shares b.go with T01 and c.go with T04).

## 2. Table formats

**⚠️ Same-file collision table** — placed BEFORE the workstream tables in the
BREAKDOWN (`templates/breakdown.md`):

```markdown
| Shared file | Tasks that touch it | Resolution |
|---|---|---|
| internal/store/pebble.go | TASK-01, TASK-02 | serialize: wave1=T01, wave2=T02 |
| web/src/api/client.ts | TASK-02, TASK-04 | serialize: wave1=T04, wave2=T02 |
```

Resolution syntax is always `serialize: wave1=T01, wave2=T02` — naming both the order
and the wave numbers, so the wave table can be cross-checked against it mechanically.

**Wave table** — for workstream READMEs (`templates/workstream-README.md`):

```markdown
| Wave | Tasks | Prereq | Parallel-safe because |
|---|---|---|---|
| 1 | TASK-01, TASK-03, TASK-04 | none | disjoint file sets (see collision table) |
| 2 | TASK-02 | wave 1 merged + siblings rebased | shares pebble.go with TASK-01 and client.ts with TASK-04 |
```

## 3. Execution-mode stamp format

Every phase/wave in a Tier L plan carries exactly one stamp line, quoting the numeric
trigger verbatim (triggers: `skills/plan-op/references/ultracode-orchestration.md` §B.1):

```markdown
Execution mode: /parallel-sweep — trigger: 4 mechanically-similar tasks (≥3 threshold), disjoint files per collision matrix, gate = `{{GATE_CMD}}`. Invocation: TASK-01,03,04,06.
```

```markdown
Execution mode: SERIAL WAVES (coordinator-driven) — trigger: TASK-02 and TASK-04 share web/src/api/client.ts (collision table row 2).
```

## 4. Paste-ready protocol block

Generated BREAKDOWNs, taskboard plans, and workstream orchestration docs embed this
text **verbatim** (do not paraphrase — executors diff it against the source of truth):

> **Coordinator owns git. Workers never push.** Each worker operates only inside its
> assigned worktree: edit, test, commit — then stop. Workers never run `git push`,
> `gh pr`, or any merge command. The coordinator runs the gate (`{{GATE_CMD}}`) in each
> finished worktree, opens the PR, merges (rebase/FF unless the repo profile says
> otherwise), and then **rebases every open sibling worktree** before dispatching
> anything else.
>
> **Per-merge sibling-rebase loop:** after EVERY merge to `origin/{{DEFAULT_BRANCH}}`:
> for each open sibling worktree, `git fetch origin && git rebase
> origin/{{DEFAULT_BRANCH}}`. A sibling that skips a rebase is a future conflict.
>
> **Conflict escalation ladder** (in order, never skip a rung): 1) clean rebase;
> 2) conflict-resolver subagent (Sonnet-class, only when the conflict spans 1–3 small
> files); 3) file-copy cherry-pick fallback — re-apply the task's file states onto a
> fresh branch from HEAD; 4) mark `rebase_blocked`, stop the lane, escalate to a human.
>
> **A wave MUST NOT start** while any of: the previous wave has an unmerged PR; any
> sibling worktree is un-rebased; the gate is red on `origin/{{DEFAULT_BRANCH}}`; or a
> `rebase_blocked` marker is unresolved.

## 5. Mermaid conventions

Dependency graphs in taskboard plans and workstream orchestration docs
(`templates/impl-plan-taskboard.md`, `templates/workstream-orchestration.md`) use:

- `flowchart LR` — left-to-right, waves read chronologically.
- `subgraph Wave1 ... end` groupings, one subgraph per wave, named `WaveN`.
- An edge `T1 --> T2` means **T2 waits for T1's merge** (not merely "is related to").
  No edge = parallel-safe, which must agree with the collision matrix — the auditor
  treats a missing edge across a collision pair as a FAIL.

```mermaid
flowchart LR
  subgraph Wave1
    T01[TASK-01 store guard]
    T03[TASK-03 api types]
    T04[TASK-04 client types]
  end
  subgraph Wave2
    T02[TASK-02 store batch]
  end
  T01 --> T02
  T04 --> T02
```
