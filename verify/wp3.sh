#!/usr/bin/env bash
# Reproduce every command in quickstarts/langchain.md, deepagents.md, adk.md and crewai.md.
# One environment per track. Installs use the network; every run after that is offline.
# The page's `git clone` runs for real (it needs the network, like the installs).
# Set CONTEXTPLAY_VERIFY_CLONE=0 to copy CONTEXTPLAY_EXAMPLES_DIR instead.
# Nothing is written inside a repository checkout.
set -euo pipefail

TUTORIALS=${CONTEXTPLAY_TUTORIALS_DIR:-$(cd "$(dirname "$0")/.." && pwd)}
EXAMPLES=${CONTEXTPLAY_EXAMPLES_DIR:-$(dirname "$TUTORIALS")/contextplay-examples}
WORK=${CONTEXTPLAY_VERIFY_DIR:-$(mktemp -d)}
TRACKS=${WP3_TRACKS:-langchain deepagents adk crewai}
# An unknown track has no expected strings, and empty strings would match any log.
for t in $TRACKS; do
  case "$t" in
    langchain | deepagents | adk | crewai) ;;
    *) echo "wp3: unknown track in WP3_TRACKS: $t" >&2; exit 2 ;;
  esac
done
mkdir -p "$WORK"
LOG="$WORK/wp3-logs"
mkdir -p "$LOG"

pass=0 fail=0 skip=0
say() { printf '%s %s\n' "$1" "$2"; }
ok() { pass=$((pass + 1)); say PASS "$1"; }
bad() { fail=$((fail + 1)); say FAIL "$1"; }
skp() { skip=$((skip + 1)); say SKIP "$1"; }

# expect NAME FILE STRING... : every string must appear in FILE
expect() {
  local name=$1 file=$2 s
  shift 2
  for s in "$@"; do
    if ! grep -qF -- "$s" "$file"; then
      bad "$name (missing: $s, log: $file)"
      return 0
    fi
  done
  ok "$name"
}

# run NAME CMD... : run a command, keep stdout and stderr together in a log
run() {
  local name=$1
  shift
  local out="$LOG/$name.log"
  if "$@" >"$out" 2>&1; then
    echo "$out"
  else
    echo "$out"
    return 1
  fi
}

for tool in uv cargo python3; do
  if ! command -v "$tool" >/dev/null; then
    skp "wp3 (needs $tool)"
    # If something went wrong: an interpreter without the requirements
if uv venv -q --python 3.13 "$WORK/bare" >/dev/null 2>&1; then
  for t in $TRACKS; do
    f="$LOG/$t-bare.log"
    "$WORK/bare/bin/python" scripts/replay.py "$t" prompt --compare >"$f" 2>&1 || true
    expect "$t: scripts in an interpreter without the requirements" "$f" "No module named 'yaml'"
  done
else
  bad "uv venv for the bare interpreter"
fi

echo "wp3: $pass passed, $fail failed, $skip skipped"
    exit 0
  fi
done

# Before you begin: the clone
cd "$WORK"
rm -rf contextplay-examples
if [ "${CONTEXTPLAY_VERIFY_CLONE:-1}" = 1 ]; then
  if git clone -q https://github.com/contextplay-ai/contextplay-examples.git; then ok "git clone contextplay-examples"; else bad "git clone contextplay-examples"; fi
else
  cp -r "$EXAMPLES" contextplay-examples
  rm -rf contextplay-examples/.venv-* contextplay-examples/.contextplay-plan
  ok "copy of $EXAMPLES stands in for git clone"
fi
cd contextplay-examples

# The pages install the planner under $HOME. Point HOME at the scratch directory,
# keeping the real toolchain and package caches.
export CARGO_HOME=${CARGO_HOME:-$HOME/.cargo}
export RUSTUP_HOME=${RUSTUP_HOME:-$HOME/.rustup}
export UV_CACHE_DIR=${UV_CACHE_DIR:-$HOME/.cache/uv}
export UV_PYTHON_INSTALL_DIR=${UV_PYTHON_INSTALL_DIR:-$HOME/.local/share/uv/python}
export HOME="$WORK/home"
mkdir -p "$HOME"

# CrewAI shell switches (crewai.md step 1), harmless for the other tracks
export CREWAI_DISABLE_TELEMETRY=true
export CREWAI_TRACING_ENABLED=false
export OTEL_SDK_DISABLED=true
unset CONTEXTPLAY_PLANNER_EXECUTABLE

# Per-track strings as NAME_track variables; macOS ships bash 3.2 without associative arrays.
at() { local name="$1_$2"; printf '%s' "${!name}"; }
SUMMARY_langchain='ContextPlay langchain · complete · model=2 · dropped=0 · run '
SUMMARY_deepagents='ContextPlay deepagents · complete · graph=2, model=2 · dropped=0 · run '
SUMMARY_adk='ContextPlay google-adk · complete · agent=3, model=2 · dropped=0 · run '
SUMMARY_crewai='ContextPlay crewai · complete · agent=2, graph=1, model=2, task=2 · dropped=0 · run '
HOOK_langchain='ContextPlay events: model'
HOOK_deepagents='ContextPlay events: model'
HOOK_adk='ContextPlay events: model, model, agent'
HOOK_crewai='ContextPlay events: graph, task, agent, model, model, agent, task, graph'
VISITOR='Visitor information: Orbit opens at 10:30 in Hall B.'
BASE_langchain='Open the survey gate at 06:40.'
BASE_deepagents='Open the survey gate at 06:40.'
BASE_adk='Dispatch note: Reserve two Gasket kit GX-42 units.'
BASE_crewai='Dispatch note: Reserve two Gasket kit GX-42 units.'
CAND_langchain='Close the survey gate at 06:40.'
CAND_deepagents='Close the survey gate at 06:40.'
CAND_adk='Priority dispatch: Reserve two Gasket kit GX-42 units.'
CAND_crewai='Priority dispatch: Reserve two Gasket kit GX-42 units.'
PKG_langchain=langchain
PKG_deepagents=deepagents
PKG_adk=google-adk
PKG_crewai=crewai
# The environment used to trigger the "No package metadata" message for each track
OTHER_langchain=adk OTHER_deepagents=adk OTHER_adk=langchain OTHER_crewai=langchain

# The pages must quote the strings this script checks
for t in $TRACKS; do
  page="$TUTORIALS/quickstarts/$t.md"
  expect "$t.md quotes the checked strings" "$page" "$(at SUMMARY "$t")" "$(at HOOK "$t")" "$VISITOR" \
    "\"result\": \"$(at BASE "$t")\"," "\"result\": \"$(at CAND "$t")\"," \
    '"scope": "prompt",' '"scope": "workflow",' '"inferences": 1,' '"inferences": 2,' \
    "No package metadata was found for $(at PKG "$t")" "No module named 'yaml'" "Experiment refused." \
    'git clone https://github.com/contextplay-ai/contextplay-examples.git' '--root "$HOME/.contextplay-plan"' \
    "$t/standalone/chain.py" "$t/prompt.py"
done

planner_ready=0
for t in $TRACKS; do
  py=".venv-$t/bin/python"

  # Before you begin: one environment per track
  if run "$t-venv" uv venv -q --python 3.13 ".venv-$t" >/dev/null \
    && run "$t-install" uv pip install -q --python "$py" -r "$t/standalone/requirements.txt" contextplay==0.1.0 >/dev/null; then
    ok "$t: uv venv and pinned install"
  else
    bad "$t: uv venv and pinned install (see $LOG)"
    continue
  fi

  # 1. Run it unchanged
  f=$(run "$t-chain" "$py" "$t/standalone/chain.py") || true
  expect "$t: chain.py unchanged" "$f" "$(at BASE "$t")"

  # 2. Observe the same file
  f=$(run "$t-observe" "$py" scripts/observe.py "$t" "$t/standalone/chain.py") || true
  expect "$t: observe chain.py" "$f" "$(at BASE "$t")" "$(at SUMMARY "$t")"

  # 3. Change the context for one call (planner installed once per clone)
  if [ "$planner_ready" = 0 ]; then
    if run planner-install cargo install -q --locked contextplay-plan --version 0.1.0 --root "$HOME/.contextplay-plan" >/dev/null; then
      ok "cargo install contextplay-plan 0.1.0"
      planner_ready=1
    else
      bad "cargo install contextplay-plan 0.1.0 (see $LOG/planner-install.log)"
      planner_ready=2
    fi
  fi
  export CONTEXTPLAY_PLANNER_EXECUTABLE="$HOME/.contextplay-plan/bin/contextplay-plan"
  "$py" scripts/replay.py "$t" prompt --compare >"$LOG/$t-prompt.json" 2>"$LOG/$t-prompt.err" || true
  expect "$t: replay prompt --compare" "$LOG/$t-prompt.json" '"scope": "prompt",' "\"result\": \"$(at BASE "$t")\"," "\"result\": \"$(at CAND "$t")\"," '"inferences": 1,'

  # 4. Run the full workflow
  "$py" scripts/replay.py "$t" workflow --compare >"$LOG/$t-workflow.json" 2>"$LOG/$t-workflow.err" || true
  expect "$t: replay workflow --compare" "$LOG/$t-workflow.json" '"scope": "workflow",' "\"result\": \"$(at BASE "$t")\"," "\"result\": \"$(at CAND "$t")\"," '"inferences": 2,'

  # What you just saw: traces, inferences and matching candidate digests
  if python3 - "$LOG/$t-prompt.json" "$LOG/$t-workflow.json" <<'EOF'
import json, sys
p, w = (json.load(open(path)) for path in sys.argv[1:])
assert p["scope"] == "prompt" and w["scope"] == "workflow"
for arm in ("baseline", "candidate"):
    assert p["arms"][arm]["trace"] == ["writer"] and p["arms"][arm]["inferences"] == 1
    assert w["arms"][arm]["trace"] == ["root", "extract", "writer"] and w["arms"][arm]["inferences"] == 2
    assert p["arms"][arm]["writer_request_sha256"] == w["arms"][arm]["writer_request_sha256"]
EOF
  then ok "$t: traces, inferences and matching writer_request_sha256"; else bad "$t: traces, inferences and digests"; fi

  # Add this to your own app: the hook example
  f=$(run "$t-hook" "$py" "$t/prompt.py") || true
  expect "$t: hook in $t/prompt.py" "$f" "$VISITOR" "$(at HOOK "$t")"

  # If something went wrong: the three quoted symptoms
  f="$LOG/$t-refused.log"
  env -u CONTEXTPLAY_PLANNER_EXECUTABLE "$py" scripts/replay.py "$t" prompt --compare >"$f" 2>&1 || true
  expect "$t: refused without planner variable" "$f" "Experiment refused. Check the pinned script, dependencies, planner, inputs and budget."


  "$py" scripts/replay.py "$t" prompt >"$LOG/$t-single.json" 2>/dev/null || true
  if python3 -c 'import json,sys; assert list(json.load(open(sys.argv[1]))["arms"]) == ["candidate"]' "$LOG/$t-single.json"; then
    ok "$t: without --compare only the candidate arm"
  else
    bad "$t: without --compare only the candidate arm"
  fi
done

# If something went wrong: observing with another track's environment
for t in $TRACKS; do
  other=".venv-$(at OTHER "$t")/bin/python"
  f="$LOG/$t-missing.log"
  if [ -x "$other" ]; then
    "$other" scripts/observe.py "$t" "$t/standalone/chain.py" >"$f" 2>&1 || true
    expect "$t: observe in another environment" "$f" "Observation setup failed before execution: No package metadata was found for $(at PKG "$t")"
  else
    skp "$t: observe in another environment (needs .venv-$(at OTHER "$t"))"
  fi
done

# If something went wrong: an interpreter without the requirements
if uv venv -q --python 3.13 "$WORK/bare" >/dev/null 2>&1; then
  for t in $TRACKS; do
    f="$LOG/$t-bare.log"
    "$WORK/bare/bin/python" scripts/replay.py "$t" prompt --compare >"$f" 2>&1 || true
    expect "$t: scripts in an interpreter without the requirements" "$f" "No module named 'yaml'"
  done
else
  bad "uv venv for the bare interpreter"
fi

echo "wp3: $pass passed, $fail failed, $skip skipped (logs in $LOG)"
[ "$fail" = 0 ]
