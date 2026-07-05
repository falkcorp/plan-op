<!-- file: skills/plan-op/references/repo-detection.md -->
<!-- version: 0.2.0 -->
<!-- guid: 6f633e63-90db-42b4-b115-8f048ed9384b -->
<!-- last-edited: 2026-07-05 -->

# Repo detection — probe ladder, profile, fingerprints, tie-breaks, degradation

Read this at the DETECT phase on the first `/plan-op` run in any repo, and again whenever the repo is not NATIVE.

## 1. Precedence ladder

```
.claude/plan-op.local.md  >  detected conventions  >  canonical defaults
```

Profile-cache semantics: the FIRST run in a repo probes, resolves every placeholder, and writes the profile (announced, one line). Every LATER run reads the profile and never re-probes, never re-asks — editing `.claude/plan-op.local.md` is the only way to change resolved settings. Delete the file to force re-detection.

## 2. Probe list

Run these before anything else (all tolerate absence — that IS the signal):

```bash
git rev-parse --show-toplevel                     # {{REPO_ABS_PATH}}; failure → not a git repo (see §7)
git worktree list                                  # worktree culture; .worktrees/ paths → worktree-mandating
git remote get-url origin 2>/dev/null              # owner detection; no remote → skip push/PR at LAND
git symbolic-ref refs/remotes/origin/HEAD 2>/dev/null  # {{DEFAULT_BRANCH}}; fallback: main, then master
ls docs/specs docs/plans docs/agent-tasks 2>/dev/null  # layout classification (below)
grep -E '^[a-z-]+:' Makefile 2>/dev/null | head -30    # gate candidates: ci > test > check
ls TODO.md CHANGELOG.md 2>/dev/null                # prepend targets at LAND
ls release-please-config.json .release-please-manifest.json .changeset .autochangelogrc 2>/dev/null
grep -lE 'release-please|auto-changelog|changesets' package.json 2>/dev/null   # CHANGELOG ownership (§2b)
ls mkdocs.yml docusaurus.config.* _config.yml antora.yml 2>/dev/null           # published-docs site (§2a)
ls docs/agent-tasks/run-sweep.sh .standards 2>/dev/null   # existing harness; NEVER re-seed if present
ls go.mod package.json Cargo.toml pyproject.toml 2>/dev/null   # language sniff → gate default (§6)
ls CLAUDE.md .claude/settings.json 2>/dev/null     # house rules; CLAUDE.md wins on conflict with this file
```

Classification:

- **NATIVE** — `docs/specs`, `docs/plans`, AND `docs/agent-tasks` all exist. Use the structure verbatim; reuse any existing ORCHESTRATION.md and run-sweep.sh, never re-seed them.
- **PARTIAL** — some docs conventions exist (a `docs/design/`, `docs/adr/`, or `docs/plans/` dir, or dated docs anywhere under `docs/`). Map onto the nearest existing convention (specs → the existing design/adr dir), create only the missing dirs the chosen tier writes into, announce creation in the tier announcement (Gate-1 manifest for Tier L). At Tier L, when `docs/agent-tasks/ORCHESTRATION.md` is absent, seed it + run-sweep.sh as in GREENFIELD — never overwrite them when present.
- **GREENFIELD** — none of the above. Create ONLY the dirs the chosen tier writes into: Tier S/M creates just the spec/plan dirs it needs; Tier L additionally creates `docs/agent-tasks/<ws>/`. Seed the package ORCHESTRATION.md + run-sweep.sh only at Tier L (so produced briefs and /parallel-sweep recommendations are actually runnable), and only when `docs/agent-tasks/ORCHESTRATION.md` is absent — never overwrite an existing one.

### 2a. Published-docs sites

If `mkdocs.yml`, `docusaurus.config.*`, Jekyll `_config.yml`, or `antora.yml` exists — or the probe shows `docs/` is the configured source of a published site (check `docs_dir:` in mkdocs.yml, `path:` in docusaurus, `source:` in _config.yml) — then `docs/` is USER-FACING and internal planning docs must NOT pollute it. Place planning docs under a profile-overridable path instead: default `docs/internal/` (kept out of the site nav; add an exclude if the generator needs one) or `.claude/plans/` if the user prefers zero footprint in `docs/`. Record the choice as `planning_docs_root:` in the emitted profile AND say so in the detection announcement: `Detected: mkdocs site — planning docs will go under docs/internal/ (override planning_docs_root in .claude/plan-op.local.md).`

### 2b. CHANGELOG/TODO ownership

If release-please, changesets, or auto-changelog configuration exists (probes above), CHANGELOG.md is machine-owned: do NOT prepend to it at LAND — a hand edit will be clobbered or break the release tooling. Record the plan in the plan docs only, set `changelog_managed: true` in the profile, and state the reason in the LAND report ("CHANGELOG.md is release-please-managed — skipped, plan recorded in docs only"). TODO.md is never machine-owned; prepend normally when present.

## 3. Live-sampling (NATIVE / PARTIAL only)

Read the 1–2 NEWEST docs of each type (`ls -t`) and copy these fingerprints exactly:

- Spec filenames: dated kebab `YYYY-MM-DD-<topic>-design.md` — confirm the date position and the `-design` suffix.
- Plan naming: dated kebab with or without a suffix; copy whichever the newest plan uses.
- TASK numbering: `TASK-NN` zero-padding width (TASK-01 vs TASK-001).
- Case convention: UPPERCASE package-level `ORCHESTRATION.md` vs lowercase per-workstream `orchestration.md`.
- Wave-table column order and the metadata middot line shape (`Priority · Effort · Tier · Depends on`).

## 4. TIE-BREAK

**Live samples win on NAMING and SECTION SHAPE; canonical rules win on HEADER CORRECTNESS.** Every produced file gets all 4 header lines, a fresh unique uuid4, and `file:` == the real output path — REGARDLESS of drift observed in sampled files (stale-path headers and missing `last-edited` occur in real corpora; never copy the drift).

Guid generation, exactly:

```bash
uuidgen | tr '[:upper:]' '[:lower:]'
# fallback if uuidgen is absent:
python3 -c "import uuid;print(uuid.uuid4())"
```

One fresh guid per file; never reuse, never hand-type. The plan-auditor fails duplicate guids across the package.

## 5. Headers policy

Default ON everywhere. When a non-falkcorp repo shows zero headers in 3 sampled `.md` files, append to the detection announcement: "no header convention detected — headers will still be emitted; set `headers: off` in `.claude/plan-op.local.md` to disable". Never silently flip headers off.

## 6. Gate resolution ladder

1. Makefile `ci` target, then `test` target → `make ci` / `make test`.
2. Language default: `go.mod` → `go build ./... && go test ./... -count=1`; `package.json` → `npm test`; `Cargo.toml` → `cargo test`; `pyproject.toml` → `pytest`.
3. One interview question (bank Q4 in `right-sizing.md`).
4. Literal marker `GATE UNDETECTED — replace before dispatch` in every brief's How-to-test section. NEVER fabricate a command that was not observed or confirmed.

## 7. Git discipline ladder

- **Worktree** `git worktree add ../<repo>-plan-<slug> -b docs/plan-<slug>` when: CLAUDE.md mandates worktrees, OR `.worktrees/` exists, OR the repo is falkcorp-owned. Never edit main in these repos.
- **Plain branch** `plan/<slug>` in ordinary foreign repos.
- **Not a git repo** → write in place + warn; skip commit/PR phases entirely.

The ladder is opened at the START of the GENERATE phase; every planning doc is written inside the plan worktree/branch, the AUDIT phase verifies there, and LAND only commits, pushes, and opens the PR.

Merge style: read from CLAUDE.md or recent merge commits (`git log --merges -5 --oneline`); default rebase/FF. A squash-merge shop's profile should pin `merge_strategy: squash` on first edit.

## 8. Placeholder table

| Placeholder | Resolution |
|-------------|------------|
| `{{REPO_ABS_PATH}}` | `git rev-parse --show-toplevel`; used in every brief's ⛔ START HERE block |
| `{{GATE_CMD}}` | ladder in §6 |
| `{{DEFAULT_BRANCH}}` | `origin/HEAD` probe; fallback main, then master |
| `{{DOCS_ROOT}}` | `docs/` or the §2a `planning_docs_root` override |
| `{{COMMIT_TRAILER}}` | default: the Co-Authored-By trailer the current harness instructs for commits; a NATIVE corpus may pin its own — profile wins |
| `{{MODEL_TIERS}}` | role names Haiku-class / Sonnet-class / Opus-class, mapped to concrete model IDs in the profile so plans never fossilize IDs |
| `{{WS}}` | workstream directory slug under `docs/agent-tasks/` (formerly `{{WS_PREFIX}}`) |
| `{{NN}}` | two-digit zero-padded task number (`TASK-NN`) |
| `{{SLUG}}` | kebab-case operation slug |
| `{{DATE}}` | today's date, `YYYY-MM-DD` |
| `{{SRC_ID}}` | source TODO/finding id the task traces to; omit if none |

## 9. Degradation table

| Missing | Behavior |
|---------|----------|
| Makefile | language-default gate (§6.2) |
| Any inferable gate | `GATE UNDETECTED — replace before dispatch` marker; never fabricate |
| gh CLI or remote | push + manual-PR instructions at LAND |
| TODO.md / CHANGELOG.md | create minimal files (announced) — unless CHANGELOG is machine-owned (§2b): skip, note why |
| Go toolchain (non-Go repo) | code blocks switch to the detected language; TDD loop semantics unchanged |
| `docs/agent-tasks/run-sweep.sh` (non-greenfield PARTIAL) | workstream `run.sh` uses its self-contained fallback (emits worktree setup + paste-ready prompts) instead of delegating |
| Any test infrastructure at all | "no automated gate" named as a RISK in the plan; every acceptance criterion made grep-checkable |

## 10. Profile write-back

First run writes `.claude/plan-op.local.md` (announced). Structure mirrors `templates/plan-op.local.example.md` — the single authoritative schema; the sample below is abridged (it omits nothing required: frontmatter first, then the 4-line HTML header, then notes):

```markdown
---
docs_root: docs
specs_dir: docs/specs
plans_dir: docs/plans
tasks_dir: docs/agent-tasks
planning_docs_root: docs          # docs/internal or .claude/plans when a published-docs site was detected (§2a)
gate_cmd: make ci                 # or "GATE UNDETECTED — replace before dispatch"
default_branch: main
merge_strategy: rebase-ff         # rebase-ff | squash | merge
commit_trailer: "Co-Authored-By: <harness-provided identity>"
changelog_managed: false          # true when release-please/changesets/auto-changelog owns CHANGELOG.md (§2b)
headers: on
write_fence: on
worktrees: auto                   # auto | required | plain-branch
gates: stop                       # stop | announce | auto — Gate 1 (manifest) + Gate 2 (spec) behavior; default stop. announce = present + veto window, proceed unless interrupted. auto = proceed without pause (NOT honored for Gate 1, which degrades auto->announce so a mis-tier is still catchable).
model_tiers:
  haiku_class: <cheap-mechanical-model-id>
  sonnet_class: <mid-logic-model-id>
  opus_class: <strong-judgment-model-id>
repo_abs_path: <filled by git rev-parse --show-toplevel>
last_detected: 2026-07-05
---
<!-- file: .claude/plan-op.local.md -->
<!-- version: 1.0.0 -->
<!-- guid: <fresh-uuid4> -->
<!-- last-edited: YYYY-MM-DD -->

plan-op resolved these settings by detection on first run. Edit any value to
override — the profile always wins over re-detection. Commit this file to pin
conventions for teammates, or add it to .gitignore for per-user settings.
```

If the repo's `.gitignore` does not cover `.claude/` and the repo shows no convention of committing `.claude/` files, suggest gitignoring the profile in the announcement — one line, no question.
