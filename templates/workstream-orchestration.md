<!-- file: templates/workstream-orchestration.md -->
<!-- version: 0.1.1 -->
<!-- guid: d19acfa3-f917-4237-8489-20fa96772d58 -->
<!-- last-edited: 2026-07-05 -->
<!--
TEMPLATE workstream-orchestration. Placeholders: {{DATE}} {{UUID}} {{DOCS_ROOT}} {{WS}} {{GATE_CMD}} {{DEFAULT_BRANCH}}. Output: {{DOCS_ROOT}}/agent-tasks/{{WS}}/orchestration.md (lowercase — package-level ORCHESTRATION.md is UPPERCASE). When emitting: drop everything above the second file: header.
-->
<!-- file: {{DOCS_ROOT}}/agent-tasks/{{WS}}/orchestration.md -->
<!-- version: 1.0.0 -->
<!-- guid: {{UUID}} -->
<!-- last-edited: {{DATE}} -->

# Orchestration — {{WS}} workstream

Read the package-level [`../ORCHESTRATION.md`](../ORCHESTRATION.md) first. This file only adds the workstream-specific wave order.

## Waves (respect `Depends on:`)

```mermaid
flowchart LR
    subgraph Wave1
      T1[TASK-01 <slug>]
      T3[TASK-03 <slug>]
    end
    subgraph Wave2
      T2[TASK-02 <slug>]
    end
    T1 --> T2
```

- **Wave 1** (parallel, independent files): TASK-01 (`<file-a>`) and TASK-03 (`<file-b>`) touch disjoint files, so they run concurrently.
- **Wave 2** (serialized): TASK-02 also edits `<file-a>`. It MUST NOT start until TASK-01's PR is merged to `origin/{{DEFAULT_BRANCH}}` and TASK-02's worktree is rebased on top of it.

## Coordinator protocol (verbatim)

<PASTE the protocol block from skills/plan-op/references/collision-waves.md §4 verbatim — do not paraphrase; executors diff it against the source of truth.>

## Run it

```bash
# from {{DOCS_ROOT}}/agent-tasks/{{WS}}/
./run.sh                 # print task list + set up worktrees
./run.sh 01 03           # wave 1 (parallel)
./run.sh 02              # wave 2 (only after TASK-01 merged + rebased)
```

After each wave: gate each worktree with `{{GATE_CMD}}`, push/PR/merge as coordinator, then rebase remaining sibling worktrees onto `origin/{{DEFAULT_BRANCH}}` before starting the next wave.
