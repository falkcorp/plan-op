<!-- file: CHANGELOG.md -->
<!-- version: 0.1.0 -->
<!-- guid: dfd555c9-a3b2-450f-91a0-2832375304cc -->
<!-- last-edited: 2026-07-05 -->

# Changelog

> Entries are **prepended** — newest release first. Never rewrite or delete
> existing entries; add a new `## <version> — <date>` block above the previous
> one and bump `version` in `.claude-plugin/plugin.json` in the same commit.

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
