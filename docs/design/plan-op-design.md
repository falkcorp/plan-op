<!-- file: docs/design/plan-op-design.md -->
<!-- version: 0.2.0 -->
<!-- guid: cff07473-6b36-44a3-9407-48917b509045 -->
<!-- last-edited: 2026-07-05 -->

# Plan-Op — plan-everything-execute-nothing operation planner

**Status:** Accepted · **Scope:** the plan-op plugin repo itself · **Parent task:** — (this doc dogfoods `templates/design-spec.md`)

## Motivation

Three recurring costs, observed across months of operation-scale planning in the
reference corpus (audiobook-organizer — referenced here only as the source of
convention fingerprints and worked examples, never as a requirement):

1. **Re-explaining conventions every session.** Every planning session re-teaches
   the same standing rules: 4-line version headers with fresh guids, worktree-first
   git, conventional commits with a trailer, `TASK-NN` brief format, wave
   serialization, exact-count status footers. The rules never change; the
   re-explanation cost is paid every time, and any omission produces
   convention-drifted output that fails review.
2. **Weak-model briefs need a generator, not heroics.** Fan-out execution
   (parallel cheap-model agents) only works when every brief is fully
   self-contained: worktree setup block, re-verify greps instead of bare line
   numbers, independently checkable acceptance criteria, an anti-over-suppression (or explicit N/A)
   test. Hand-writing these to that standard is slow and error-prone; the corpus
   itself contains header/guid copy bugs and stale-path headers precisely because
   humans and ad-hoc sessions produced them without a mechanical audit.
3. **Planning sessions drift into execution.** "While you're in there" requests
   mid-plan turn a planning session into an unreviewed implementation session. The
   deliverable stops being a reviewable package and becomes a diff nobody scoped.

Plan-op turns the whole pipeline — right-sizing, evidence gathering, spec, plan,
breakdown, briefs, audit — into one command with tier-scaled human gates and a
mechanical write-fence, portable to any repo.

## Goals

- **One command in, one package out.** `/plan-op <idea>` produces the complete
  planning package in the target repo's `docs/` tree, committed on a branch with a
  PR, in a single session.
- **Right-sized.** Trivial ideas get declined, small ones get one doc, only
  genuinely fan-out-shaped operations get the full orchestration stack. No
  orchestration package below Tier L; Tier-0 ideas are declined, not padded.
- **Portable.** Works in NATIVE repos (full docs conventions present), PARTIAL
  repos (some), and GREENFIELD repos (none) via a three-layer precedence: explicit
  profile → detection → canonical defaults. First run writes
  `.claude/plan-op.local.md`; later runs never re-probe or re-ask.
- **Mechanically audited.** Every cited anchor is grep-verified at planning-time
  HEAD; the same-file collision matrix is computed, not eyeballed; headers, guids,
  Run:/Expected: pairs, and required sections are linted before commit.
- **Plan-only, enforced.** A state-file-gated `PreToolUse` hook blocks writes
  outside the planning allowlist while a run is active; all planning-phase agents
  are read-only; only the main session writes files, and only inside the plan
  worktree/branch created at the start of the GENERATE phase — commit, push, and
  PR happen only at LAND.
- **Weak-model-proof briefs.** Every `TASK-NN` brief is executable by a cold,
  cheap model with zero questions: inline protocol, re-verify greps, checkable
  acceptance boxes, explicit gate command or `GATE UNDETECTED` marker.

## Non-goals (v1)

- **Execution orchestration** — deferred. Running the produced waves is
  `/parallel-sweep`'s (or an equivalent coordinator's) job; plan-op only stamps
  `Execution mode:` recommendations into the plan.
- **Multi-repo planning** — deferred. One target repo per run; cross-repo
  initiatives get one package per repo.
- **Non-git targets** — deferred beyond write-in-place + warn (no commit/PR
  phases).
- **Enforcing gates at execution time** — out of scope by construction. Nothing
  in a produced plan can force a foreign session to honor Run:/Expected: pairs;
  the plugin hardens artifacts instead (checkboxes, grep-checkable
  done-conditions, Execution-mode stamps).

## Tier rubric (summary)

Full thresholds, decline script, and interview bank:
`skills/plan-op/references/right-sizing.md`.

| Tier | Numeric trigger | Artifacts | Gates |
|---|---|---|---|
| 0 | ≤1–2 files, no design tension | none — declined | — |
| S | ≤~5 files, one PR, no contested decisions, no data risk | `templates/mini-plan.md` → one plan doc | 0 |
| M | new mechanism / contested decisions / ≤3 PRs / **any data-touching step** | `templates/design-spec.md` + `templates/impl-plan-tdd.md` | 1 (spec) |
| L | ≥4 assignable tasks OR ≥2 waves OR ≥3 workstreams OR fan-out audience | spec + `templates/impl-plan-taskboard.md` + `templates/breakdown.md` + workstream package (`templates/task-brief.md`, `templates/workstream-README.md`, `templates/workstream-orchestration.md`, `templates/workstream-run.sh`); + `templates/roadmap.md` at ≥2 workstreams; + `templates/agent-tasks-ORCHESTRATION.md` and `templates/agent-tasks-run-sweep.sh` when `docs/agent-tasks/ORCHESTRATION.md` is absent (GREENFIELD or PARTIAL) | 2 (manifest, spec) + mechanical audit |

Irreversible-stakes answers force Tier ≥ M. Confident-proceed announces tier +
fired threshold + exact file list in ≤3 lines and proceeds (veto window);
ambiguity triggers exactly one AskUserQuestion with the three tiers as options.

## Decisions (locked)

Losing alternatives are named because "we considered X" is the part that stops
re-litigation.

1. **S/M/L + Tier-0 decline** — over a 4-tier scheme (losing option: separate
   "XL/program" tier). Roadmap-at-≥2-workstreams is an L add-on, not a tier;
   a fourth tier added a classification boundary without adding a distinct
   artifact set.
2. **Tier-scaled gates** — over unconditional approval gates on every run (losing
   option: always gate). A gate on a Tier-S mini-plan doubles its cost for no
   information; the ≤3-line confident-proceed veto window is the cheap substitute.
   Residual risk (mis-scoped S ships with only the veto line as protection) is
   accepted for speed.
3. **Canonical-wins header tie-break** — over pure live-sampling (losing option:
   copy whatever the corpus does). The corpus's own drift (stale-path headers,
   missing `last-edited`) must never be replicated: live samples win on naming and
   section shape; canonical rules win on header correctness — 4 lines, fresh
   unique uuid4, `file:` path equal to the real output path.
4. **Two commands, resume as a flag** — over three commands (losing option: a
   separate `/plan-op-resume`). `--resume` shares every phase with a fresh run;
   only `/plan-op-audit` has a genuinely different contract (audit an existing
   stack at HEAD, no generation), so only it earns a command.
5. **Both brief-verifier AND plan-auditor** — over either alone (losing option:
   one combined checker). They catch disjoint defect classes: the brief-verifier
   role-plays a cold weak model and fails on *executability* defects (missing
   worktree block, uncheckable acceptance); the plan-auditor is mechanical and
   fails on *validity* defects (grep with zero hits at HEAD, duplicate guid,
   overlapping tasks in the same wave). Both run for Tier L.
6. **Write-fence shipped now, state-file-gated** — over deferring the hook
   (losing option: prompt-only enforcement in v1). Prompt-only "never execute"
   directives fail exactly when they matter (mid-session scope creep). Gating on
   the run-state file plus 24 h staleness self-clean plus the `write_fence: off`
   profile switch bounds the false-positive risk to an acceptable level.
7. **Command + skill + references** — over the two rejected packaging shapes:
   - *Single monolithic prompt* (everything in `commands/plan-op.md`): rejected
     because the pipeline is variant-sized — a Tier-S run must not pay the token
     cost of Tier-L wave protocol, judge-panel prompts, and 13 template
     skeletons. Progressive disclosure (lean `skills/plan-op/SKILL.md`, seven
     lazily-read references, templates loaded per-artifact) keeps the common path
     cheap and the rare paths complete.
   - *Skill-only, no command*: rejected because description-triggered skills
     misfire — the operator's personal plan-first skill and the
     parallel-refactor-sweep skill already contest "plan"/"parallel" phrasing.
     A slash command is an unambiguous entry point, supports `--tier`/`--resume`
     flags and inline `!` probes, and lets the skill description stay
     deliberately narrow.
   - *Per-repo copies* (check the methodology into each repo's `docs/`):
     rejected because N copies drift independently and fixes never propagate —
     the exact failure mode the plugin exists to end. One public plugin +
     per-repo `.claude/plan-op.local.md` profiles separates the invariant
     methodology from the repo-varying settings.

### Revision 0.2.0 (2026-07-05) — first-real-run refinements

The v0.1.0 dogfood run (a Tier-L concurrency-parallelization package, 34 files)
surfaced four design gaps, each now closed:

8. **Skeleton-first GENERATE** (`references/skeleton.md`) — the "compute the
   collision matrix, never eyeball it" non-negotiable had no mechanism. A Tier-L
   package repeats the matrix, task IDs, and waves across ~5 documents; authored
   independently they drift. Now the GENERATE phase authors ONE skeleton (the
   source of truth for every cross-referenced fact) and every document is a
   projection of it. Rejected alternative: keep per-document authoring and rely on
   the auditor to catch drift — reactive, and it caught real drift in the run.
9. **Task polarity in idempotency** — the single task-brief template assumed
   additive work; a delete/redirect task inherited an already-done grep that
   searched the file it deletes (reads "done" forever). Idempotency direction now
   follows a `polarity` field (additive → presence-grep; removal/transform →
   absence-grep). Chosen over a full task-kind enum, which would be
   domain-flavored and bloat the template.
10. **No bare line numbers** — invariant 2 now bans unanchored `file:line`
    citations *everywhere*, edit-target or "copy-from" reference alike. The run's
    verifiers failed 4 briefs on an unanchored copy-source line; a reference drifts
    exactly like an edit target, and the universal rule removes verifier ambiguity.
11. **`gates:` profile flag** (`stop`|`announce`|`auto`, default `stop`) — Gate 1
    and Gate 2 were unconditional hard STOPs, friction for autonomous operators.
    `announce` keeps the veto window at near-zero friction. `auto` is deliberately
    NOT honored at Gate 1 (manifest) — the last cheap moment to catch a mis-tier
    before N files exist is worth keeping.

## State model

Two files, both in the target repo, both plain markdown/JSON:

- **Run state** — `.claude/state/plan-op-<slug>.json`:
  `{phase, tier, mode, artifacts: [{path, status: pending|written|committed}]}`.
  Written after every phase; doubles as the write-fence activation flag; deleted
  at close. `--resume` re-stats each `artifacts[].path` on disk rather than
  trusting `status`.
- **Profile** — `.claude/plan-op.local.md`: YAML frontmatter
  (`specs_dir`, `plans_dir`, `tasks_dir`, `planning_docs_root`, `gate_cmd`,
  `default_branch`, `merge_strategy`, `commit_trailer`, `headers`, `write_fence`,
  `changelog_managed`, `model_tiers`, `repo_abs_path`, `last_detected`) +
  human-readable prose. Wins over detection; never re-probed while present.
  Authoritative schema: `templates/plan-op.local.example.md`.

## Components

- **C1 — Commands.** `commands/plan-op.md` (thin: prime directive, arg gate,
  inline `!` detection probes, delegate to the skill) and
  `commands/plan-op-audit.md` (mechanical re-audit of an existing stack at HEAD).
- **C2 — Skill + references.** `skills/plan-op/SKILL.md` (lean orchestrator:
  phase pipeline, tier table, template index, ultracode quick rules,
  non-negotiables, checkpoint schema) plus seven references under
  `skills/plan-op/references/`: `right-sizing.md`, `repo-detection.md`,
  `ultracode-orchestration.md`, `house-conventions.md` (standing rules inlined so
  output is correct in repos with no shared-standards submodule),
  `weak-model-proofing.md`, `collision-waves.md`, `audit-checklist.md`.
- **C3 — Agents.** `agents/repo-scout.md` (read-only evidence, disjoint scopes,
  strict JSON; its greps become brief re-verify blocks verbatim),
  `agents/design-judge.md` (one adversarial lens per instance,
  CONFIRMED/CHALLENGED verdicts surfaced at the spec gate),
  `agents/brief-verifier.md` (cold-weak-model role-play over every brief),
  `agents/plan-auditor.md` (mechanical: greps at HEAD, collision matrix, header
  lint). All read-only; only the main session writes.
- **C4 — Templates.** Thirteen convention-exact skeletons under `templates/`
  (see the tier rubric table for the full list), each opening with an HTML
  comment documenting its placeholders. No absolute paths or repo-specific
  commands; `{{REPO_ABS_PATH}}`, `{{GATE_CMD}}`, `{{DEFAULT_BRANCH}}`,
  `{{COMMIT_TRAILER}}`, `{{MODEL_TIERS}}` fill from the profile.
- **C5 — Hook + script.** `hooks/hooks.json` (`PreToolUse` on
  `Edit|Write|MultiEdit|NotebookEdit|Bash`) → `scripts/write-fence.sh`
  (state-file-gated allowlist: `docs/**`, `.claude/**`, `CHANGELOG.md`,
  `TODO.md`, root-level `*.md`, and any path outside the repo; `git`/`gh`
  commands always pass; >24 h stale state self-cleans; disabled by
  `write_fence: off`).

## Ultracode decision tables (summary)

Full triggers, skip rules, and dispatch prompts:
`skills/plan-op/references/ultracode-orchestration.md`. Both surfaces use numeric
triggers so no run-time judgment is needed.

**A. Agents during the planning run** (all read-only):

| Agent | Dispatch when | Skip when |
|---|---|---|
| repo-scouts (2–5) | idea spans ≥3 subsystems; OR relevant files >15; OR first run in unfamiliar repo; OR planner has read <20% of files it must cite | Tier S; or LSP + a few greps suffice |
| design-judge panel (2–3 lenses) | ≥2 viable architectures survive AND stakes irreversible (or user-flagged) | any Tier S/M plan without irreversible stakes |
| brief-verifier (1/brief, parallel) | always, over every generated brief | — |
| plan-auditor | always for Tier L; Tier M when >10 anchors cited; header lint always | — |

**B. `Execution mode:` stamps inside produced Tier-L plans** (every phase/wave
carries one, citing the trigger it satisfied):

| Stamp | Trigger |
|---|---|
| `/parallel-sweep` (or equivalent) | ≥3 mechanically similar tasks with a clear pattern, OR ≥20 callsites across ≥3 files — AND disjoint files within the wave, Bucket-1 briefs, local per-worktree gate |
| SERIAL WAVES (coordinator-driven) | brief-able tasks share files; the collision-table row is the justification |
| SINGLE-AGENT (strong model) | judgment tasks: design-adjacent, migration semantics, irreversible writes — never parallelized, never weak-tier |
| NOT AGENT WORK | Bucket 2 (needs design first) and Bucket 3 (operational, no code deliverable) |

Model tiers are role names (`haiku-class` / `sonnet-class` / `opus-class`)
resolved from the profile so plans never fossilize model IDs. Tier S/M plans get
at most one line of execution advice.

## Milestones

Additive except M3, which is the one flag-gated behavior-changing milestone.

- **M1 — Templates + skill + command** (additive). All 13 templates,
  `skills/plan-op/SKILL.md` + references, `commands/plan-op.md`. Tiers S/M fully
  functional; Tier L generates without agent verification.
- **M2 — Agents + audit** (additive). The four agents, the AUDIT-phase mechanical
  audit wiring, `commands/plan-op-audit.md`.
- **M3 — Write-fence hook** (behavior-changing, flag-gated). `hooks/hooks.json` +
  `scripts/write-fence.sh`. Default active, gated on the run-state file, disabled
  per repo via `write_fence: off`.
- **M4 — Marketplace publish** (additive). `.claude-plugin/plugin.json` +
  `.claude-plugin/marketplace.json` (`plugins[0].source: "."`), pre-publish grep
  audit + CI guard, release tag.

## Files

All files are new; the repo is greenfield. Authoritative tree with one-liners:
the repo root README (`README.md`) and this doc's Components section. No files
outside this repo are modified; per-target-repo writes happen only at plan time,
only under the target's `docs/` tree, `.claude/`, `CHANGELOG.md`, `TODO.md`.

## Testing

Dogfood matrix — each row is a full `/plan-op` run in a disposable checkout:

| Test | Asserts |
|---|---|
| NATIVE run (the reference corpus repo) | Output is byte-convention-identical to the corpus: dated-kebab spec name, `TASK-NN` zero-padding, UPPERCASE package `ORCHESTRATION.md` untouched (never re-seeded), wave tables and breakdown buckets match live section shape; every header has fresh unique guid + real path |
| PARTIAL run (repo with `docs/` but no agent-tasks layout) | Maps specs/plans onto existing dirs, creates only missing ones, announces structure creation in the tier announcement; no orchestration package below Tier L |
| GREENFIELD run (bare repo, no docs, no Makefile) | Seeds `docs/specs|plans|agent-tasks/`, package `ORCHESTRATION.md` + `run-sweep.sh`; gate resolves to language default or `GATE UNDETECTED — replace before dispatch`; briefs remain runnable |
| Tier-0 decline | Trivial idea produces a one-paragraph decline, zero files, hands back to plan-first |
| `--resume` after kill -9 mid-GENERATE | Re-stats artifacts on disk, regenerates only missing ones, audit re-runs after resume |
| `/plan-op-audit` on an aged package | Stale grep (zero hits at HEAD) fails the audit; duplicate guid fails; overlapping tasks in one wave fail |
| Write-fence | Mid-run `Write` to a source file is blocked; `Write` to `docs/**` passes; stale (>24 h) state file self-cleans and unblocks; `write_fence: off` disables |

## Rollback

- **Full:** `/plugin uninstall plan-op@plan-op` — the plugin holds no state
  outside target repos.
- **Fence only:** `write_fence: off` in the target repo's
  `.claude/plan-op.local.md`.
- **Detection reset:** delete `.claude/plan-op.local.md`; next run re-detects.
- **Produced packages:** plain docs on a branch — close the PR, delete the
  branch.

## Open questions

- ~~Which hook schema field names does the current Claude Code release expect in
  `hooks/hooks.json`?~~ Resolved: verify against the hook-development docs at
  authoring time; recorded as a caveat in the header comment of
  `scripts/write-fence.sh` (`hooks/hooks.json` is comment-free JSON).
- ~~Do subagents spawned during a fenced session inherit the `PreToolUse`
  hook?~~ Resolved as *documented-unverified*: flagged in `README.md` and in
  `scripts/write-fence.sh`'s header comment; the fence is defense-in-depth, and
  all planning-phase agents are read-only regardless.
- ~~Should templates track the corpus live?~~ Resolved: templates are a snapshot;
  live samples beat templates on naming/shape at plan time; periodic sync
  releases refresh the snapshot.
