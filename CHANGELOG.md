<!-- file: CHANGELOG.md -->
<!-- version: 0.2.0 -->
<!-- guid: dfd555c9-a3b2-450f-91a0-2832375304cc -->
<!-- last-edited: 2026-07-05 -->

# Changelog

> Entries are **prepended** — newest release first. Never rewrite or delete
> existing entries; add a new `## <version> — <date>` block above the previous
> one and bump `version` in `.claude-plugin/plugin.json` in the same commit.

## 0.2.0 — 2026-07-05

First-real-run refinements, from a Tier-L dogfood package (concurrency
parallelization, 34 files) that exposed four design gaps.

### Added

- **Skeleton-first generation** — new reference
  [skills/plan-op/references/skeleton.md](skills/plan-op/references/skeleton.md).
  Tier-L packages are now authored from one authoritative skeleton and every
  document is a projection of it, so the collision matrix / task IDs / waves can
  never drift between documents. Wired into the GENERATE phase, non-negotiables,
  and the references index in [SKILL.md](skills/plan-op/SKILL.md).
- **`gates:` profile flag** (`stop` | `announce` | `auto`, default `stop`) —
  Gate 1 (manifest) and Gate 2 (spec) can now be softened to a veto window
  (`announce`) or skipped (`auto`, not honored at Gate 1) for autonomous
  operators. Added to the profile schema
  ([templates/plan-op.local.example.md](templates/plan-op.local.example.md),
  [repo-detection.md](skills/plan-op/references/repo-detection.md),
  [README.md](README.md)).

### Changed

- **Task polarity drives idempotency** — [task-brief.md](templates/task-brief.md)
  gains a `{{POLARITY}}` switch (additive | removal | transform); the already-done
  grep now points the right direction (presence for additive, absence for
  removal/transform). [weak-model-proofing.md](skills/plan-op/references/weak-model-proofing.md)
  invariant 10 and [brief-verifier.md](agents/brief-verifier.md) FAIL condition 8
  updated so a removal task that greps for the thing it removes is caught.
- **No bare line numbers** — invariant 2 now bans unanchored `file:line`
  citations everywhere (edit target OR "copy-from"/"mirror" reference); enforced
  by [brief-verifier.md](agents/brief-verifier.md) condition 2 and a new
  mechanical check in [audit-checklist.md](skills/plan-op/references/audit-checklist.md) §1.
- **CLOSE phase** now states the plan worktree stays open until the PR merges and
  must be removed then (was silent, leaving stale worktrees).

## 0.1.0 — 2026-07-05

### Added

- Initial release.
- `/plan-op` command ([commands/plan-op.md](commands/plan-op.md)) — one idea
  in, a right-sized planning package out (Tier S mini-plan → Tier M spec +
  TDD impl plan → Tier L full stack with breakdown, task briefs, and
  workstreams). Plans everything, executes nothing.
- `/plan-op-audit` command ([commands/plan-op-audit.md](commands/plan-op-audit.md)) —
  re-run the mechanical audit on an existing plan stack against current HEAD.
- 4 agents: [agents/repo-scout.md](agents/repo-scout.md),
  [agents/design-judge.md](agents/design-judge.md),
  [agents/brief-verifier.md](agents/brief-verifier.md),
  [agents/plan-auditor.md](agents/plan-auditor.md) — all read-only; only the
  main session writes files.
- 13 templates under [templates/](templates/): mini-plan, design-spec,
  impl-plan-tdd, impl-plan-taskboard, breakdown, task-brief,
  workstream-README, workstream-orchestration, workstream-run.sh,
  agent-tasks-ORCHESTRATION, agent-tasks-run-sweep.sh, roadmap, and
  plan-op.local.example profile.
- 7 references under [skills/plan-op/references/](skills/plan-op/references/):
  right-sizing, repo-detection, ultracode-orchestration, house-conventions,
  weak-model-proofing, collision-waves, audit-checklist.
- Write-fence hook ([hooks/hooks.json](hooks/hooks.json) +
  [scripts/write-fence.sh](scripts/write-fence.sh)) — blocks edits outside
  `docs/**`, `.claude/**`, `CHANGELOG.md`, and `TODO.md` while a plan-op run
  is active; self-cleans stale state after 24h; `write_fence: off` profile
  switch.
- CI hygiene guard (`.github/workflows/hygiene.yml`) — fails the build on any
  private-infra string in the tree and validates both plugin manifests.
