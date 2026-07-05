<!-- file: README.md -->
<!-- version: 0.2.0 -->
<!-- guid: 7c7d5258-bb1d-4abe-b9ac-bf58a365863d -->
<!-- last-edited: 2026-07-05 -->

# plan-op

Plan an entire operation without executing any of it.

`/plan-op <idea>` takes one idea and produces a complete, execution-ready planning
package — right-sized from a single plan doc up to a full design-spec →
implementation-plan → breakdown → weak-model-proof task-brief stack with dependency
waves and mechanical audit gates — written into the **target repo's** `docs/` tree.
It never implements, refactors, or executes any planned work. The documents are the
deliverable; execution belongs to a later session (or to a coordinator workflow such
as `/parallel-sweep`), armed with briefs that a cold, weak model can follow without
asking a single question.

The plugin bakes in one operator's standing conventions (versioned file headers,
worktree-first git discipline, conventional commits, exact-count status footers,
coordinator-owns-git wave protocol) so they never have to be re-explained — and it
detects and adapts to each target repo's own conventions on first run.

## Install

```
/plugin marketplace add falkcorp/plan-op
/plugin install plan-op@plan-op
```

Then **start a new Claude Code session** — plugins load at session start. Verify
with `/help`: `/plan-op` and `/plan-op-audit` should list as `(plugin:plan-op)`.

### Team rollout (optional)

Check this into the target repo's `.claude/settings.json`; teammates get the plugin
on trust-prompt acceptance:

```json
{
  "extraKnownMarketplaces": {
    "plan-op": { "source": "github", "repo": "falkcorp/plan-op" }
  },
  "enabledPlugins": ["plan-op@plan-op"]
}
```

### Local development loop

```
git clone https://github.com/falkcorp/plan-op
/plugin marketplace add /path/to/plan-op     # directory source
/plugin install plan-op@plan-op
```

Changes take effect on the next session. Later, update installed copies everywhere
with `/plugin marketplace update plan-op`.

## Tier matrix

The first thing `/plan-op` does with an idea is right-size it. Tier selection is
scored against numeric thresholds (`skills/plan-op/references/right-sizing.md`);
when classification is unambiguous the command announces the tier and the exact
planned file list in ≤3 lines and proceeds — a one-word veto window, no question
asked. `--tier=S|M|L` overrides everything. Any irreversible-stakes answer
(data migration, mass deletion, prod-state mutation) forces Tier ≥ M.

| Tier | Fires when | Output | Gates |
|---|---|---|---|
| **0** | Trivial: ≤1–2 files, no design tension | **Declined** — one paragraph: "this is a direct task"; hands back to a plan-first workflow or direct execution. A single TASK brief only if you insist. | — |
| **S** | ≤~5 files, one PR, no contested decisions, no data risk | One mini-plan doc | 0 |
| **M** | New mechanism or contested decisions, one executor, ≤3 PRs, **or any data-touching step regardless of size** | Design spec + TDD implementation plan | 1 (spec approval) |
| **L** | ≥4 independently assignable tasks, OR ≥2 waves, OR ≥3 workstreams, OR fan-out audience | Spec + taskboard plan + BREAKDOWN + workstream package; + roadmap when ≥2 workstreams; + `ORCHESTRATION.md`/`run-sweep.sh` seeded when `docs/agent-tasks/ORCHESTRATION.md` is absent (greenfield or partial); never overwritten when present | 2 (manifest, spec) + mechanical audit |

### What lands in the target repo, per tier

Tier S — one file:

```
docs/plans/2026-07-05-<slug>-plan.md
```

Tier M — two files:

```
docs/specs/2026-07-05-<topic>-design.md
docs/plans/2026-07-05-<topic>.md
```

Tier L — the full stack:

```
docs/specs/2026-07-05-<topic>-design.md
docs/plans/2026-07-05-<topic>.md              # taskboard plan: waves, model table, TASK bodies
docs/agent-tasks/BREAKDOWN-2026-07-05.md      # 3-bucket sort + same-file collision table
docs/agent-tasks/<workstream>/
├── README.md                                  # wave table + ground rules
├── orchestration.md                           # mermaid waves + MUST-NOT-start conditions
├── run.sh                                     # delegates to ../run-sweep.sh when present
├── TASK-01-<slug>.md                          # weak-model-proof briefs: ⛔ START HERE
├── TASK-02-<slug>.md                          #   worktree block, re-verify greps,
└── ...                                        #   acceptance checkboxes, commit trailer
```

Tier L add-ons:

```
docs/<initiative>/00-ROADMAP.md               # only when the plan spans ≥2 workstreams
docs/agent-tasks/ORCHESTRATION.md             # seeded when absent (greenfield or partial); never overwritten
docs/agent-tasks/run-sweep.sh                 # seeded when absent (greenfield or partial); never overwritten
```

> **Terminology:** plan-op **Tier 0/S/M/L** sizes the planning package; the
> roadmap's **Rank 0/1/2** orders initiative impact; **model tiers**
> (`haiku-class`/`sonnet-class`/`opus-class`) name executor capability — three
> distinct scales.

Exact directory names bend to the target repo: an existing `docs/adr/` or
`docs/design/` is used instead of creating `docs/specs/`, and so on — see
`skills/plan-op/references/repo-detection.md`.

## Commands

### `/plan-op`

```
/plan-op <idea>                    # inline idea text
/plan-op @docs/ideas/big-one.md    # long ideas via @-file inclusion
/plan-op <idea> --tier=M           # override right-sizing
/plan-op --resume                  # resume the most recent interrupted run
/plan-op --resume <slug>           # resume a specific run
/plan-op --amend <slug|path> <what to add>   # amend an existing package
```

Empty arguments print usage plus a one-line tier matrix and stop. `--resume` reads
`.claude/state/plan-op-<slug>.json`, re-stats every listed artifact on disk (it does
not trust recorded status), and continues from the first incomplete phase.
`--amend` loads an EXISTING plan package (by slug, or by a path to its plan doc or
workstream dir) and applies the new idea text as additions/updates on top of it —
e.g. `/plan-op --amend search-rework also cover the legacy v1 index migration`.

### `/plan-op-audit`

```
/plan-op-audit docs/agent-tasks/<workstream>/
/plan-op-audit docs/plans/2026-07-05-<topic>.md
```

Executes the plan-auditor's checklist (contract in
`skills/plan-op/references/audit-checklist.md`) in-session against an **existing**
plan stack at current HEAD: executes every re-verify grep, recomputes the file-collision
matrix, lints headers/guids/required sections and Run:/Expected: pairs. Use it
weeks after planning, before dispatching briefs into a repo that has moved — anchor
drift is the most common way old briefs go stale.

## The per-repo profile: `.claude/plan-op.local.md`

The first `/plan-op` run in a repo probes conventions (docs layout, Makefile gate
targets, default branch, merge style, language) and writes the resolved profile to
`.claude/plan-op.local.md`. Subsequent runs load it and never re-probe or re-ask.
Edit it to override anything; commit it to pin conventions for teammates, or
gitignore it for per-machine settings. Full example:
`templates/plan-op.local.example.md`.

```markdown
---
docs_root: docs
planning_docs_root: docs        # docs/internal or .claude/plans when a published-docs site was detected
specs_dir: docs/specs
plans_dir: docs/plans
tasks_dir: docs/agent-tasks
repo_abs_path: /abs/path/to/clone
default_branch: main
gate_cmd: "make ci"             # or: GATE UNDETECTED — replace before dispatch
merge_strategy: rebase-ff       # rebase-ff | squash | merge
commit_trailer: "Co-Authored-By: <harness default>"
changelog_managed: false        # true when release-please/changesets/auto-changelog owns CHANGELOG.md
headers: on                     # off = do not stamp version headers (foreign repos)
write_fence: on                 # off = disable the PreToolUse plan-only fence
worktrees: auto                 # auto | required | plain-branch
gates: stop                     # stop | announce | auto — Gate 1/Gate 2 stops. announce = veto window, no hard stop (good for autonomous work); auto = no pause (degrades to announce at Gate 1)
model_tiers:
  haiku_class: "<concrete cheap model id>"
  sonnet_class: "<concrete mid model id>"
  opus_class: "<concrete strong model id>"
last_detected: YYYY-MM-DD
---
<!-- file: .claude/plan-op.local.md -->
<!-- version: 1.0.0 -->
<!-- guid: <fresh-uuid4> -->
<!-- last-edited: YYYY-MM-DD -->

Notes for humans go here; the frontmatter is what the plugin reads.
```

(This mirrors the authoritative schema in `templates/plan-op.local.example.md`;
if the two ever disagree, the template wins.)

If no gate command can be detected or confirmed, briefs carry a literal
`GATE UNDETECTED — replace before dispatch` marker instead of a fabricated command.

## What it never does

`/plan-op` never executes the planned work — not even if asked mid-session.
"Actually, just do task 1" gets redirected to the produced brief.

This is enforced mechanically, not just by prompt. A `PreToolUse` hook
(`hooks/hooks.json` → `scripts/write-fence.sh`) intercepts `Edit`, `Write`,
`MultiEdit`, `NotebookEdit`, and `Bash` while a plan-op run is active and blocks
writes outside the planning allowlist (`docs/**`, `.claude/**`, `CHANGELOG.md`,
`TODO.md`, `*.md` at the repo root, and any path outside the repo; `git`/`gh`
commands always pass):

- **Scoping:** the fence is active only while a fresh run-state file
  (`.claude/state/plan-op-<slug>.json`) exists. The command writes it at start and
  deletes it at close, so the hook is inert outside plan-op runs.
- **Staleness:** a state file older than 24 h (e.g. after a crash) self-cleans
  instead of blocking unrelated edits.
- **Disable:** set `write_fence: off` in `.claude/plan-op.local.md` to turn the
  fence off for that repo entirely.
- **Caveat (unverified):** whether subagents spawned during a fenced session
  inherit the hook has not been verified across Claude Code versions (see the
  header comment in `scripts/write-fence.sh`). The fence is
  defense-in-depth; the primary guarantee remains the prime directive in the
  command and skill, and the fact that all planning-phase agents are read-only.

## Migration from a personal plan-first skill

plan-op supersedes single-session "plan first" skills **for operation-level
planning only**. If you keep a personal plan-first skill (single-PR `PLAN.md`
gating before a refactor), narrow its description so it no longer claims
multi-document or operation planning — otherwise both skills can fire on the same
phrasing. The intended division of labor:

- **plan-first (personal skill):** one PR, one `PLAN.md`, then execute in-session.
- **plan-op (this plugin):** whole operations; multi-document packages; never
  executes. Its Tier-0 decline path explicitly hands trivial ideas back to
  plan-first.

## Contributing and sync policy

The templates in `templates/` are a snapshot of a mature falkcorp documentation
corpus (dated-kebab spec names, `TASK-NN` briefs, wave tables, breakdown
three-bucket sort). Live style drifts; at plan time, live samples from the target
repo win over shipped templates on naming and section shape, while canonical rules
win on header correctness. Expect periodic sync releases that refresh the
templates against the corpus — pin a release tag if you need stability.

This is a public repo. A pre-publish audit and CI grep guard forbid absolute
paths, hostnames, IP addresses, and any production evidence anywhere in the tree;
templates must stay fully parameterized (`{{REPO_ABS_PATH}}`, `{{GATE_CMD}}`,
`{{DEFAULT_BRANCH}}`, `{{COMMIT_TRAILER}}`, …). PRs that introduce any of the
above will fail CI.

Design doc for the plugin itself: `docs/design/plan-op-design.md`.

## License

MIT — see `LICENSE`.
