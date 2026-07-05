<!-- file: skills/plan-op/references/house-conventions.md -->
<!-- version: 0.1.1 -->
<!-- guid: 21027a3a-251f-425a-9a30-c7e2ac0553e3 -->
<!-- last-edited: 2026-07-05 -->

# House Conventions — Self-Sufficient Fallback

**Precedence rule:** if the target repo has `.standards/` or its own CLAUDE.md, read
those during the DETECT phase — **they win on conflict**. This file is the fallback so
plan-op output is correct anywhere: repos with no standards submodule, users without a
private global CLAUDE.md. Every convention below is generic; placeholders resolve from
`.claude/plan-op.local.md`.

## 1. File version headers

Every file plan-op produces carries a 4-line version header. Formats by file type:

**Markdown / HTML / YAML / JSON-with-comments:**

```markdown
<!-- file: docs/specs/2026-07-05-example-design.md -->
<!-- version: 1.0.0 -->
<!-- guid: 4c1f2e3d-0a9b-4c8d-9e7f-123456789abc -->
<!-- last-edited: 2026-07-05 -->
```

**Go** — comment lines immediately before `package`:

```go
// file: internal/example/example.go
// version: 1.0.0
// guid: 4c1f2e3d-0a9b-4c8d-9e7f-123456789abc
// last-edited: 2026-07-05
```

**Shell** — `#` lines immediately after the shebang:

```bash
#!/usr/bin/env bash
# file: scripts/example.sh
# version: 1.0.0
# guid: 4c1f2e3d-0a9b-4c8d-9e7f-123456789abc
# last-edited: 2026-07-05
```

Rules:

- **Fresh uuid4 per NEW file; keep the existing guid on edits.** Duplicate guids across
  a package are an audit failure (`skills/plan-op/references/audit-checklist.md` §3).
- Generate guids with a real generator, never by hand:

  ```bash
  uuidgen | tr '[:upper:]' '[:lower:]'
  # fallback where uuidgen is absent:
  python3 -c "import uuid; print(uuid.uuid4())"
  ```

- Bump `version` and update `last-edited` on **EVERY** change, no matter how small.
  New files start at `1.0.0`.
- The `file:` line must equal the real repo-relative path of the file. Canonical header
  rules beat any drifted live sample in the target repo.
- JSON files get no header (JSON has no comments).

## 2. Commits

Conventional commits: `type(scope): description`. Allowed types: `feat`, `fix`,
`refactor`, `test`, `docs`, `chore`, `perf`, `ci`. Every commit ends with the trailer
`{{COMMIT_TRAILER}}` (resolved from the profile; may be empty in foreign repos).

```text
docs(plan): add ingest-pipeline planning package

{{COMMIT_TRAILER}}
```

## 3. Git discipline

- **Never edit the main/primary checkout.** Use the detection ladder: worktree
  (`git worktree add ../<repo>-plan-<slug> -b docs/plan-<slug>`) in repos that mandate
  it (CLAUDE.md says so, or `.worktrees/` exists); plain branch `plan/<slug>` in
  ordinary repos; not a git repo → write in place, warn, skip commit/PR.
- All changes land through PRs. Default merge style is **rebase/FF, never squash**,
  unless the repo profile or its CLAUDE.md says otherwise.
- Remove worktrees immediately after their PR merges (`git worktree remove` +
  `git worktree prune`). `git worktree list` should stay short.

## 4. Coordinator-owns-git

For any multi-agent execution the produced plans describe:

- **Workers never run `git push`, `gh pr`, or any merge.** Workers commit inside their
  own worktree and stop.
- The coordinator gates each worktree with `{{GATE_CMD}}`, opens the PR, merges, then
  **rebases all open sibling worktrees after every merge**.
- Conflict escalation ladder, in order: clean rebase → conflict-resolver subagent
  (Sonnet-class, 1–3 small files) → file-copy cherry-pick fallback →
  `rebase_blocked` + human.
- Wave N+1 must not start until wave N's PR is merged to `origin/{{DEFAULT_BRANCH}}`
  and every sibling has rebased. Paste-ready protocol text lives in
  `skills/plan-op/references/collision-waves.md` §4.

## 5. Status honesty

Every status update — in chat, in a handoff report, in a produced plan's progress
section — ends with exactly three lines:

```text
COMPLETED: <n> — <list>
REMAINING: <n> — <list>
BLOCKED: <n> — <list>
```

Never "all done", "complete", or "finished" without a number backing it up. Aggregate
claims without counts are a convention violation.

## 6. Data-op safety

Any planned operation that touches persisted data follows these defaults, and the
produced spec/plan must state each one explicitly:

- **Dry-run by default** — the destructive path requires an explicit flag.
- Behavior changes ship behind a **named, default-off feature flag**.
- Destructive operations **mark rows (tombstone/soft-delete), never hard-delete** in
  the first pass; a separate, later purge step removes marked rows.
- **Versioned completion flags** so a re-run can tell what already happened.
- Every long-running operation is **resumable** — progress checkpoints, idempotent
  steps.

## 7. Docs hygiene

- Content longer than ~300 lines goes to a file, never into chat. Respond with a
  summary + file path.
- **Prepend** entries to CHANGELOG.md and TODO.md incrementally as items complete —
  never replace the body wholesale, never batch at the end.
  - **Ownership caveat:** if a changelog bot or release-automation tool owns the file
    (generated markers, `<!-- managed by ... -->` comments, or the repo's CLAUDE.md
    says so), **skip the prepend** and note the skip in the handoff report instead of
    fighting the bot.
- After major merged work, the target repo may follow an executive-summary process
  (`docs/status/`, merge-dated, plain language, no code or paths — see the target
  repo's `docs/process/` if present). plan-op never writes one itself, but generated
  plans' post-ship step reminds the executor of it.

## 8. Evidence discipline

- Every claim about the codebase carries `file:line` **plus a grep that resolves at
  HEAD**. An unanchored line number is a defect (audit-checklist §1).
- Comparisons show data on both sides ("before: 41 leaks in 25 components; after: 0")
  — never a one-sided "much faster".
- Anchors cited in briefs come verbatim from greps actually run this session
  (provenance rule, `skills/plan-op/references/ultracode-orchestration.md` §A.1).
