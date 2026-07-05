#!/bin/sh
# file: scripts/write-fence.sh
# version: 0.1.1
# guid: 9c111c04-aeca-4c80-80a6-5411969f850a
# last-edited: 2026-07-05
#
# plan-op write-fence: PreToolUse hook enforcing plan-don't-execute while a
# /plan-op run is active. The fence is armed ONLY while a fresh (<24h) state
# file .claude/state/plan-op-*.json exists in the target repo; otherwise this
# script is a no-op fast path and the hook is inert.
#
# Allowed write targets while armed: docs/**, .claude/**, CHANGELOG.md,
# TODO.md, *.md at the repo root, and anything outside the repo entirely
# (scratchpad, sibling plan worktrees). git/gh invocations are allowed --
# the coordinator creates the plan worktree/branch at the start of the
# GENERATE phase and lands the plan (commit + push + PR) at the LAND phase.
#
# Failure posture: fail OPEN (allow + stderr warning) whenever parsing is
# ambiguous -- this hook must never brick the user's shell. Fail CLOSED
# (exit 2) only on clear violations, e.g. `sed -i` or a redirection targeting
# a source file inside the repo. This fence guards an honest planner against
# scope creep; it is not a security boundary against a determined bypass.
# Out of scope (same honest-planner posture): interpreter one-liners that
# open files for writing (e.g. python -c "open(p,'w')") are not inspected.
#
# Caveat (verify against current Claude Code behavior): subagent tool calls
# may or may not inherit PreToolUse hooks. The plan-op skill therefore also
# enforces the same rule procedurally: only the main session ever writes
# files, and only inside the plan worktree during the GENERATE phase.
#
# Pure POSIX sh: no jq, no awk, no network, no eval. Stdin JSON is parsed
# best-effort with shell parameter expansion + grep/sed.

# --- locate repo root ---------------------------------------------------
ROOT=${CLAUDE_PROJECT_DIR:-}
if [ -z "$ROOT" ]; then
  ROOT=$(git rev-parse --show-toplevel 2>/dev/null) || ROOT=$PWD
fi
STATE_DIR="$ROOT/.claude/state"

# --- fast path: no plan-op state files at all -> inert ------------------
set -- "$STATE_DIR"/plan-op-*.json
[ -e "$1" ] || exit 0

# --- staleness gate: only state files newer than 24h arm the fence ------
# Stale files are IGNORED and REPORTED (a crashed run must not fence
# unrelated edits a day later); they are left in place for --resume triage.
fresh=""
stale=""
for f in "$@"; do
  [ -e "$f" ] || continue
  if [ -n "$(find "$f" -mtime -1 2>/dev/null)" ]; then
    fresh=$f
  else
    stale="$stale $f"
  fi
done
if [ -n "$stale" ]; then
  echo "plan-op write-fence: ignoring stale state file(s):$stale (>24h old; delete them or re-run /plan-op --resume)" >&2
fi
[ -n "$fresh" ] || exit 0

# --- profile switch: write_fence: off disables the fence ----------------
prof="$ROOT/.claude/plan-op.local.md"
if [ -f "$prof" ] && grep -Eq '^[[:space:]]*write_fence:[[:space:]]*(off|false)[[:space:]]*$' "$prof"; then
  exit 0
fi

# --- read + parse hook payload (best-effort, jq-free) -------------------
payload=$(cat)

# First-occurrence JSON string extraction. ${var#*pattern} strips through
# the FIRST match, so a later occurrence of the key inside file content
# cannot shadow the real field. Escaped \" and \\ inside the value are
# handled via control-char placeholders; other escapes stay literal (fine
# for pattern matching).
json_str() { # $1 = key; prints value of first "key":"..." occurrence
  rest=${payload#*"\"$1\""}
  [ "$rest" = "$payload" ] && return 1
  e1=$(printf '\001')
  e2=$(printf '\002')
  printf '%s' "$rest" | tr '\n' ' ' \
    | sed 's/^[[:space:]]*:[[:space:]]*"//' \
    | sed "s/\\\\\\\\/$e1/g; s/\\\\\"/$e2/g" \
    | sed 's/".*//' \
    | sed "s/$e2/\"/g; s/$e1/\\\\/g"
}

tool=$(json_str tool_name) || tool=""
cwd=$(json_str cwd) || cwd=""
[ -n "$cwd" ] || cwd=$PWD

block() {
  echo "plan-op write-fence: plan-op run active (state: $fresh): writes outside docs/, .claude/, CHANGELOG.md, TODO.md are blocked -- attempted target: $1. Planning only -- implementation belongs to the produced briefs. Set write_fence: off in .claude/plan-op.local.md to disable." >&2
  exit 2
}

warn_allow() {
  echo "plan-op write-fence: WARNING: could not confidently parse $1; allowing (fail-open)." >&2
  exit 0
}

# allowed <path>: 0 = allowed, 1 = fenced. Relative paths resolve against
# the session cwd. Paths outside the repo are always allowed (scratchpad,
# ../<repo>-plan-<slug> sibling worktrees).
allowed() {
  p=$1
  case "$p" in
    /*) : ;;
    *) p="$cwd/$p" ;;
  esac
  p=$(printf '%s' "$p" | sed 's#/\./#/#g; s#//*#/#g')
  # A `..` segment could route through an allowed prefix into fenced space
  # (docs/../src/x.go); treat it as unresolvable and fail open with warning.
  case "/$p/" in
    */../*) warn_allow "path with .. segments: $p" ;;
  esac
  case "$p" in
    "$ROOT"/*) : ;;
    "$ROOT") return 1 ;;
    *) return 0 ;;
  esac
  rel=${p#"$ROOT"/}
  case "$rel" in
    docs/*|.claude/*|CHANGELOG.md|TODO.md) return 0 ;;
    */*) return 1 ;;
    *.md) return 0 ;;
  esac
  return 1
}

# --- file-editing tools: exact target path from tool_input --------------
case "$tool" in
  Edit|Write|MultiEdit)
    fp=$(json_str file_path) || fp=""
    [ -n "$fp" ] || warn_allow "file_path for $tool"
    allowed "$fp" || block "$fp"
    exit 0
    ;;
  NotebookEdit)
    fp=$(json_str notebook_path) || fp=""
    [ -n "$fp" ] || warn_allow "notebook_path"
    allowed "$fp" || block "$fp"
    exit 0
    ;;
  Bash)
    : ;;
  *)
    exit 0 ;;
esac

# --- Bash: inspect the command for write patterns -----------------------
cmd=$(json_str command) || cmd=""
[ -n "$cmd" ] || warn_allow "Bash command"

# git/gh are the coordinator's landing tools (worktree add, commit, push,
# gh pr create). The fast path applies ONLY to simple commands: a compound
# command (any shell separator present) falls through to write-pattern
# inspection, so `git status; echo x > src/main.go` cannot ride the git
# prefix past the fence. Pure-git compounds still pass -- their segments
# contain no write patterns.
case "$cmd" in
  git|gh|git\ *|gh\ *)
    case "$cmd" in
      *';'*|*'|'*|*'&'*|*'$('*|*'`'*) : ;;
      *) exit 0 ;;
    esac
    ;;
esac

# Strip redirections that never write files, then look for write patterns:
# sed -i, tee, > / >>, dd of=, and mv/cp/rm/truncate/install/touch in
# command position.
stripped=$(printf '%s\n' "$cmd" \
  | sed -e 's/[0-9]*>&[0-9-]*//g' \
        -e 's_[0-9]*>>*[[:space:]]*/dev/null__g' \
        -e 's_[0-9]*>>*[[:space:]]*/dev/stderr__g')

wants_write=no
case "$stripped" in
  *'sed -i'*|*'>'*) wants_write=yes ;;
esac
if [ "$wants_write" = no ] \
   && printf '%s\n' "$stripped" | grep -Eq '(^|[;|&]|\$\(|`)[[:space:]]*(mv|cp|rm|tee|truncate|install|touch|dd)([[:space:]]|$)|[[:space:]]\|[[:space:]]*tee([[:space:]]|$)'; then
  wants_write=yes
fi
[ "$wants_write" = no ] && exit 0

# Candidate write targets.
# collect_after <ERE> [last]: split the command into segments on ; | & and
# extract unquoted, non-option, path-ish tokens after the write command in
# EVERY segment (not just the last occurrence in the whole line, which let
# `rm src/a.go && rm docs/old.md` slip the first deletion through). With
# "last", keep only each segment's final path-ish token (cp destination).
collect_after() {
  printf '%s\n' "$stripped" \
    | tr ';|&' '\n\n\n' \
    | sed -nE "s/.*(^|[([[:space:]])($1)[[:space:]]+/ /p" \
    | while IFS= read -r seg; do
        toks=$(printf '%s\n' "$seg" \
          | tr ' \t' '\n\n' \
          | sed '/^$/d' \
          | grep -Ev "^['\"-]" \
          | grep -Ev '^/dev/' \
          | grep -E '(/|\.[A-Za-z0-9_]+$)')
        if [ "${2:-}" = last ]; then
          printf '%s\n' "$toks" | sed -n '$p'
        else
          printf '%s\n' "$toks"
        fi
      done
  return 0
}

# 1) redirection targets (harmless ones already stripped above)
redir=$(printf '%s\n' "$stripped" \
  | grep -oE '>>?[[:space:]]*[^[:space:];&|<>)]+' \
  | sed -E 's/^>>?[[:space:]]*//')

# 2) in-place edits: sed -i FILE... (drop unquoted sed scripts like s/x/y/)
inplace=$(collect_after 'sed[[:space:]]+(-[^i[:space:]][^[:space:]]*[[:space:]]+)*-i[^[:space:]]*' | grep -Ev '^[sy][/,#|]')

# 3) tee outputs, mv/rm/truncate/install/touch args (mv mutates both ends),
#    cp destination (last path-ish arg per segment; sources are read-only)
teeout=$(collect_after 'tee')
mvrm=$(collect_after '(mv|rm|truncate|install|touch)')
cpdst=$(collect_after 'cp' last)

# 4) dd output files: of=<target>
ddout=$(printf '%s\n' "$stripped" \
  | grep -oE 'of=[^[:space:];&|<>)]+' \
  | sed 's/^of=//' \
  | grep -Ev '^/dev/')

any=no
for t in $redir $inplace $teeout $mvrm $cpdst $ddout; do
  # Tokens carrying quotes, $vars, or backticks came from quoted/dynamic
  # context we cannot resolve -- skip them (fail open below).
  case "$t" in
    *'"'*|*"'"*|*'$'*|*'`'*) continue ;;
  esac
  any=yes
  allowed "$t" || block "$t"
done

if [ "$any" = no ]; then
  echo "plan-op write-fence: WARNING: write-like Bash command but no checkable target extracted; allowing (fail-open). Command: $cmd" >&2
fi
exit 0
