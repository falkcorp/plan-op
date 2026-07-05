---
description: Mechanically audit an existing plan/workstream package against HEAD
argument-hint: [path-to-plan.md | path-to-workstream-dir] [--apply]
allowed-tools: Read, Grep, Glob, Edit, Bash(git:*), Bash(grep:*), Bash(ls:*), Bash(gh:*)
---

<!-- file: commands/plan-op-audit.md -->
<!-- version: 0.1.2 -->
<!-- guid: 298ece41-c0f3-4dd5-a79e-e0f9c225f67f -->
<!-- last-edited: 2026-07-05 -->

Re-run the mechanical plan audit on an EXISTING planning package — typically weeks after it was written, immediately before dispatching its briefs — to catch anchor drift, header rot, and wave/collision violations against the repo as it stands NOW.

## Argument gate

Input: $ARGUMENTS

- First non-flag token = the target: a plan doc path or a workstream directory. If it is missing, list candidate targets (!`ls docs/plans docs/agent-tasks 2>/dev/null`) and STOP — do not guess.
- `--apply` flag (optional): authorizes you to APPLY the fix-ups this audit proposes. Without it, this command is strictly read-only: report only, edit nothing.
- Any other `--` token: warn (`ignoring unknown flag: <token>`) and ignore.

If the target is a directory, Glob every `.md` and `.sh` in it (plus the companion BREAKDOWN / plan / spec docs it references) — the whole package is the audit unit, not one file. If the target is a single doc, also audit the companion docs its Spec:/Companion-to lines reference.

## Audit procedure

Read `${CLAUDE_PLUGIN_ROOT}/skills/plan-op/references/audit-checklist.md` and execute it literally against the target:

1. **Anchor re-verification** — run every re-verify grep found in the docs at current HEAD. Report every zero-hit anchor (the code moved or was deleted) and every grep that now matches MORE sites than the brief assumes (ambiguous anchor).
2. **Collision matrix** — recompute the same-file collision matrix from every task's Exact-files / Files list. Assert every overlapping task pair sits in different waves; report any same-wave overlap as a violation.
3. **Doc lint** — for every `.md` in the package: 4-line version header present; guid unique across the whole package; `file:` path equals the real on-disk path; required sections present per doc type; every `Run:` has a paired `Expected:`; every TASK brief has an anti-over-suppression test wherever it adds a filter/guard/veto/skip/dedupe path, or an explicit `Anti-over-suppression: N/A` line otherwise; the gate command is resolved or carries the explicit `GATE UNDETECTED — replace before dispatch` marker.

## Report format

Emit a single table `| Check | Status | Detail |` (one row per check per doc where it matters — pass rows may be aggregated), followed by a **repair list**: the exact edits needed, per file, precise enough to apply mechanically.

- **Default (no `--apply`)**: DO NOT edit any file. The report and repair list are the entire output.
- **With `--apply`**: after printing the report, land the repairs via this ladder — never edit the default branch or the current checkout in place:
  1. Create a dedicated worktree/branch: `git worktree add ../<repo>-plan-audit-<slug> -b docs/plan-audit-<slug>` (or, in repos without worktree discipline, `git checkout -b docs/plan-audit-<slug>` from the default branch).
  2. Apply exactly the repairs in the repair list there — nothing beyond them. Bump each edited file's version + `last-edited` (keep its guid), then re-run the failed checks to confirm they now pass.
  3. Conventional commit: `docs(plan): re-anchor <slug> package`, push the branch, and open a PR. NEVER auto-merge — offer the PR for review.

  Repairs that require judgment (e.g. an anchor whose code was deleted — the brief needs re-planning, not a text fix) are NEVER auto-applied; leave them in the report marked `needs replan`.

End every run with exact counts:
`COMPLETED: <n> — <checks passed>` / `REMAINING: <n> — <findings open (or applied, with --apply)>` / `BLOCKED: <n> — <items needing user decision / replan>`

<!--
Usage examples:
  /plan-op-audit docs/agent-tasks/search-rework/
  /plan-op-audit docs/plans/2026-07-05-search-rework.md --apply
-->
