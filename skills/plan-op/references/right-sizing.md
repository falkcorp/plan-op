<!-- file: skills/plan-op/references/right-sizing.md -->
<!-- version: 0.1.1 -->
<!-- guid: 063dc06b-096d-47e6-a5c9-05a975e69c10 -->
<!-- last-edited: 2026-07-05 -->

# Right-sizing — tier rubric, decline script, interview bank

Read this BEFORE classifying an idea and BEFORE asking the user anything. The goal is to spend planning effort proportional to the operation — a padded Tier-0 package and an under-planned data migration are both failures.

## 1. Scoring rubric

Score the idea on five axes. Each axis maps to a tier floor; the operation's tier is the MAX across axes.

| Axis | Tier 0 | Tier S | Tier M | Tier L |
|------|--------|--------|--------|--------|
| **Files touched** | 1–2 | ≤5 | 6–15 (S/M boundary — Character decides, see below) | >15 |
| **Subsystems** | 1 | 1 | 2 | ≥3 |
| **Reversibility** | pure code | pure code | ANY persisted-data / schema / prod-state step | same as M, at scale |
| **Character** | mechanical | mechanical or simple logic | new mechanism, contested decisions | mix incl. judgment tasks |
| **Execution audience** | self | self or one strong agent, one PR | one executor, ≤3 PRs | weak-model fan-out, OR ≥4 assignable tasks, OR ≥2 waves, OR ≥3 workstreams |

**Files-axis combination rule:** the Files axis alone forces a higher tier only at >15 files. 6–15 files is an S/M boundary, not an automatic M — the Character axis decides it: mechanical / pure-rename work at 6–15 files scores **S**; a new mechanism or non-trivial logic at 6–15 files scores **M**.

Hard forcing rules, applied after the max:

- **Any irreversible axis forces ≥ M.** A 3-line change that rewrites persisted keys is Tier M — the spec's Rollback and dry-run sections are the point.
- **A fan-out audience forces L.** If the work will be dispatched to weak-model agents, they need the full brief package regardless of file count.
- `--tier` on the command line overrides everything, including forcing rules (the user owns the risk; note the override in the tier announcement).

**Decision procedure:** compute the tier from the max forcing axis. If two axes disagree by ≥2 tiers (e.g. files says S, audience says L), the idea is AMBIGUOUS — ask (§3). Otherwise proceed confidently (§2).

## 2. Confident-proceed rule

When classification is unambiguous — most runs — do NOT ask. Announce in ≤3 lines and PROCEED:

```
Tier M — threshold fired: "any data-touching step regardless of size" (step 3 rewrites the book index keyspace).
Will write: docs/specs/2026-07-05-index-rewrite-design.md, docs/plans/2026-07-05-index-rewrite.md
Gate: spec approval before the impl plan. Say "stop" or "--tier=S" to override.
```

The announcement IS the veto window. Name the tier, quote the threshold that fired verbatim from the rubric, and list the exact planned files. Then continue without waiting — a user who disagrees says so in one word.

## 3. Ambiguity question

When axes disagree by ≥2 tiers, ask ONE AskUserQuestion with the three tiers as options. Each option is labeled with its exact outputs and gates; pre-state the recommended option:

- **Tier S (mini-plan)** — one doc: `docs/plans/YYYY-MM-DD-<slug>-plan.md`. Zero gates.
- **Tier M (spec + TDD plan)** — design spec + implementation plan; one approval gate on the spec. *(recommended: the schema change makes this the floor)*
- **Tier L (full package)** — spec + taskboard plan + breakdown + TASK-NN briefs with waves; two gates + mechanical audit.

Never ask a second tier question. Whatever the user picks is final for the run.

## 4. Tier-0 decline script

Deliver verbatim, then stop:

> This is a direct task, not an operation — a full planning package would cost more than the work itself. Recommend: use plan-first (single-PR PLAN.md) or just execute it with a worktree + conventional commit. If you still want a brief, I can write ONE self-contained TASK brief — say the word.

Do not pad Tier-0 ideas into packages. Do not write any file for a declined idea unless the user explicitly takes the single-brief offer.

## 5. Interview bank

One AskUserQuestion batch, MAX 4 questions, drawn only from this bank. Every question carries a smart default so "accept all defaults" is a valid one-word answer.

| # | Question | Smart default |
|---|----------|---------------|
| 1 | **Scope boundary** — "Should this include <adjacent subsystem X>, or defer it?" | **Defer**, listed under Non-goals (v1) in the spec |
| 2 | **Risk posture** — "Any data-touching step ships dry-run-by-default behind a default-off flag — override?" | **Keep** dry-run-by-default |
| 3 | **Locked decisions** — "Anything already decided that I must record verbatim and not re-litigate?" | **None** |
| 4 | **Gate command** (only if undetectable) — "What command must pass before any PR?" | Mark **GATE UNDETECTED — replace before dispatch** |

Rules:

- Skip any question the idea text already answers.
- Skip the WHOLE interview when all four are answerable — state each inferred answer in one line ("Scope: deferring the importer — the idea says 'index only'.").
- Tier S skips the interview unconditionally.
- NEVER ask about standing conventions: headers, worktrees, commit format, brief format, status counts. Those are resolved by detection (`repo-detection.md`) and the profile, not the user.

## 6. Worked examples

**A. "Rename `GetBookByID` to `FetchBook` across the codebase" (~30 callsites, 12 files, one subsystem, pure code, self-executed).**
Files: 12 → the 6–15 S/M boundary, so the combination rule applies and the Character axis decides. Character: mechanical pure-rename → the boundary resolves to **S**. No data risk, no design tension, one PR. → **Tier S**, one mini-plan, plus the single permitted execution-advice line: "consider /parallel-sweep — 30 callsites across 12 disjoint files meets the ≥20-callsite trigger."

**B. "Add a dedup guard that writes a new `verified_at` field on every merge" (4 files, 2 subsystems, NEW persisted field).**
Reversibility axis fires: persisted schema change → **forces ≥ M**. New mechanism + contested decision (where does the guard live?) confirms. → **Tier M**: design spec (with data model + rollback) + TDD impl plan, one spec gate, dry-run-by-default question defaulted to keep.

**C. "Migrate the store layer from library A to library B across 3 packages, then fan the mechanical call-site updates out to agents" (>15 files, 3 subsystems, fan-out audience).**
Fan-out audience → **forces L**; ≥3 subsystems and >15 files agree. → **Tier L**: spec + taskboard plan + BREAKDOWN + workstream package with TASK-NN briefs, collision matrix, wave table, Execution-mode stamps; Gate 1 manifest, Gate 2 spec approval, mechanical audit before commit.
