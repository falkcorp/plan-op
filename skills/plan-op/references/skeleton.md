<!-- file: skills/plan-op/references/skeleton.md -->
<!-- version: 0.1.0 -->
<!-- guid: 584a8249-634a-4fa9-a9a6-ca085da6fa6d -->
<!-- last-edited: 2026-07-05 -->

# Skeleton-First Generation (Tier L)

The method the GENERATE phase uses to keep a multi-document package internally
consistent: **author one authoritative intermediate — the skeleton — then project
it onto every template.** Read this before generating any Tier L package.

## Why

A Tier L package repeats the same facts across many files. The collision matrix
alone appears in the spec, the taskboard plan, the BREAKDOWN, every workstream
README, and every workstream `orchestration.md`. Task IDs, exact-file lists,
tiers, waves, and `Depends on:` edges all recur. If each document is authored
independently, they drift — a task lands in wave 2 in the README and wave 3 in
the mermaid, the breakdown lists four tasks and the plan lists five. Drift is the
failure mode this method exists to prevent, and it is exactly what the
"**collision matrix is COMPUTED from Exact-files lists, never eyeballed**"
non-negotiable demands.

Skeleton-first makes that non-negotiable operational: the matrix is computed once,
from one place, and every document is a mechanical projection of it. Two documents
can never disagree about a fact neither of them authored.

## The skeleton

Before writing any package document, author the skeleton: the single source of
truth for every cross-referenced fact. Hold it inline or as a scratch artifact
(e.g. under the run's state dir). One entry per task:

```json
{
  "profile": { "docs_root": "docs", "gate_cmd": "make ci", "default_branch": "main",
               "repo_abs_path": "/abs/path", "commit_trailer": "..." },
  "reuse": [ { "name": "registry.RunItems", "file": "...", "signature": "...",
              "verify_grep": "grep -n ..." } ],
  "tasks": [
    {
      "id": "TASK-01", "ws": "dedup-engine", "slug": "booksigscan-shard",
      "title": "...", "src_id": "CONC-1",
      "priority": "P1", "effort": "L", "tier": "Opus-class",
      "why_tier": "one line", "depends_on": null,
      "polarity": "additive",            // additive | removal | transform  (drives idempotency direction)
      "review_critical": true,
      "exact_files": ["internal/dedup/engine.go"],
      "verified_anchors": [ { "claim": "...", "grep_cmd": "grep -n ...", "expect": "1 hit ~L3638" } ],
      "shared_state": "the emitted map (~3348) must be mutex-guarded ...",
      "reuse_ref": "registry.RunItems"
    }
  ],
  "workstreams": [ { "ws": "dedup-engine", "order": 1, "exec_mode": "SERIAL WAVES ...",
                     "waves": [["TASK-01"],["TASK-02"]] } ],
  "buckets": { "b2": [...], "b3": [...] }
}
```

Fields are the union of what the templates need — nothing is invented at
projection time. `verified_anchors[].grep_cmd` are the greps the scouts actually
ran this session (provenance rule); they become the briefs' re-verify blocks
verbatim. `polarity` decides the idempotency-check direction (see
`weak-model-proofing.md` invariant 10). `kind`-style specialization (a delete task
must not inherit the additive acceptance/idempotency text) is driven off
`polarity` — a `removal`/`transform` task gets absence-checks, an `additive` task
gets presence-checks.

## Compute, don't author

1. **Collision matrix** — parse `tasks[].exact_files` into `file → [tasks]`; every
   file with ≥2 tasks is a collision row. Derive waves per `collision-waves.md` §1.
   Never hand-write the matrix into a document; project the computed one.
2. **Waves and mermaid edges** — from the computed matrix + `depends_on`. The
   README wave table, the orchestration mermaid, and the taskboard graph are three
   renderings of the SAME wave assignment. Render, don't re-derive.
3. **Every document is a projection.** Spec, taskboard, breakdown, roadmap, and each
   workstream's README/orchestration/run.sh/briefs are filled from the skeleton.
   The plan-auditor then recomputes the matrix independently
   (`audit-checklist.md` §2) and FAILs any document that disagrees with it —
   which, if you projected correctly, is impossible.

## Rule

If a fact appears in two documents, it came from ONE skeleton field. If you find
yourself typing a task ID, a wave number, or a file path directly into a second
document, stop — put it in the skeleton and project both documents from it. When a
task's file list changes mid-draft, edit the skeleton and re-project; never patch
the downstream documents by hand (stale matrices are how two agents end up
rebasing each other's half-merged edits).
