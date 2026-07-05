<!-- file: templates/plan-op.local.example.md -->
<!-- version: 0.2.0 -->
<!-- guid: a65a1ca2-5696-4e82-a2f9-7c48c3a0f796 -->
<!-- last-edited: 2026-07-05 -->
<!--
TEMPLATE plan-op.local.example. This file is the SINGLE AUTHORITATIVE profile schema — other docs mirror it. Placeholders: <fresh-uuid4> YYYY-MM-DD plus every YAML value below (all are detected on first run). Output: .claude/plan-op.local.md in the TARGET repo — the live per-repo profile. If the output file exists, plan-op reads it INSTEAD of probing; delete it to force re-detection. When emitting: drop everything above the opening `---` — the emitted file starts with the YAML frontmatter, and the 4-line header sits immediately after the closing `---`.
-->
---
# plan-op per-repo profile. Detected on first run; edit to override. plan-op
# reads this INSTEAD of probing on every later run.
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
gates: stop                     # stop | announce | auto — Gate 1/Gate 2 stop behavior. stop = hard STOP + wait (default). announce = present + veto window, proceed unless interrupted. auto = no pause (degrades to announce at Gate 1 so a mis-tier stays catchable). Autonomous operators usually want: gates: announce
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

Notes for humans: commit this file to pin conventions for teammates, or add it to .gitignore for personal overrides. Delete it to force re-detection.
