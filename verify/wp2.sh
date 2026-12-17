#!/usr/bin/env bash
# Reproduce every command in quickstarts/python.md and quickstarts/langgraph.md.
# Installs use the network. Example runs are offline.
# The page's `git clone` runs for real (it needs the network, like the installs).
# Set CONTEXTPLAY_VERIFY_CLONE=0 to copy CONTEXTPLAY_EXAMPLES_DIR instead.
# The pages install the planner under $HOME/.contextplay-plan. This script points
# HOME at the scratch directory and installs it there, or reuses
# CONTEXTPLAY_PLANNER_EXECUTABLE when it already points at an executable.
# Nothing is written inside a repository checkout.
set -euo pipefail

TUTORIALS="${CONTEXTPLAY_TUTORIALS_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
EXAMPLES_DIR="${CONTEXTPLAY_EXAMPLES_DIR:-$(dirname "$TUTORIALS")/contextplay-examples}"
WORK="${CONTEXTPLAY_VERIFY_DIR:-$(mktemp -d)}/wp2"
failures=0

pass() { printf 'PASS %s\n' "$1"; }
fail() { printf 'FAIL %s\n' "$1"; failures=$((failures + 1)); }
skip() { printf 'SKIP %s\n' "$1"; }

# check NAME EXPECTED... -- COMMAND...
# Runs COMMAND, then requires every EXPECTED string with grep -F.
check() {
  local name="$1"; shift
  local expected=()
  while [ "$1" != "--" ]; do expected+=("$1"); shift; done
  shift
  local out
  if ! out="$("$@" 2>&1)"; then
    fail "$name (exit status)"
    printf '%s\n' "$out" | tail -n 5 | sed 's/^/  /'
    return 0
  fi
  local item
  for item in "${expected[@]}"; do
    if ! printf '%s\n' "$out" | grep -qF -- "$item"; then
      fail "$name (missing: $item)"
      return 0
    fi
  done
  pass "$name"
}

for tool in uv cargo; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    skip "wp2 (needs $tool)"
    exit 0
  fi
done

# The pages must quote the strings this script checks.
for page in python langgraph; do
  f="$TUTORIALS/quickstarts/$page.md"
  missing=""
  for s in 'git clone https://github.com/contextplay-ai/contextplay-examples.git' \
           '--root "$HOME/.contextplay-plan"' 'Experiment refused.' "No module named 'yaml'" \
           '"scope": "prompt",' '"scope": "workflow",' '"inferences": 1,' '"inferences": 2,'; do
    grep -qF -- "$s" "$f" || missing="$s"
  done
  if [ -z "$missing" ]; then pass "$page.md quotes the checked strings"; else fail "$page.md quotes the checked strings (missing: $missing)"; fi
done

mkdir -p "$WORK"
cd "$WORK"
rm -rf contextplay-examples
if [ "${CONTEXTPLAY_VERIFY_CLONE:-1}" = 1 ]; then
  if git clone -q https://github.com/contextplay-ai/contextplay-examples.git; then
    pass "git clone contextplay-examples"
  else
    fail "git clone contextplay-examples"
    exit 1
  fi
else
  cp -r "$EXAMPLES_DIR" contextplay-examples
  rm -rf contextplay-examples/.venv-* contextplay-examples/.contextplay-plan
  pass "copy of $EXAMPLES_DIR stands in for git clone"
fi
cd contextplay-examples

# The pages install the planner under $HOME. Point HOME at the scratch directory,
# keeping the real toolchain and package caches.
export CARGO_HOME="${CARGO_HOME:-$HOME/.cargo}"
export RUSTUP_HOME="${RUSTUP_HOME:-$HOME/.rustup}"
export UV_CACHE_DIR="${UV_CACHE_DIR:-$HOME/.cache/uv}"
export UV_PYTHON_INSTALL_DIR="${UV_PYTHON_INSTALL_DIR:-$HOME/.local/share/uv/python}"
export HOME="$WORK/home"
mkdir -p "$HOME"

# Before you begin (both pages)
uv venv -q --python 3.13 .venv-python
uv pip install -q --python .venv-python/bin/python -r python/standalone/requirements.txt contextplay==0.1.0
uv venv -q --python 3.13 .venv-langgraph
uv pip install -q --python .venv-langgraph/bin/python -r langgraph/standalone/requirements.txt contextplay==0.1.0
pass "install environments"

# Planner (Before you begin, both pages)
if [ -x "${CONTEXTPLAY_PLANNER_EXECUTABLE:-}" ]; then
  pass "planner (reused $CONTEXTPLAY_PLANNER_EXECUTABLE)"
else
  cargo install -q --locked contextplay-plan --version 0.1.0 --root "$HOME/.contextplay-plan"
  export CONTEXTPLAY_PLANNER_EXECUTABLE="$HOME/.contextplay-plan/bin/contextplay-plan"
  pass "planner (cargo install contextplay-plan 0.1.0)"
fi

# report FILE ARM FIELD prints one field of a replay report.
report() {
  .venv-python/bin/python -c 'import json, sys
d = json.load(open(sys.argv[1]))
print(d["arms"][sys.argv[2]][sys.argv[3]])' "$@"
}

# quickstarts/python.md
check "python 1 run unchanged" "FRAGILE | Glass Laboratory Jars" -- \
  .venv-python/bin/python python/standalone/chain.py
check "python 2 observe" "FRAGILE | Glass Laboratory Jars" "ContextPlay python · complete · model=2 · dropped=0 · run " -- \
  .venv-python/bin/python scripts/observe.py --config python/standalone/observe.yaml python python/standalone/chain.py
check "python 3 prompt scope" '"scope": "prompt",' '"result": "FRAGILE | Glass Laboratory Jars",' '"result": "HANDLE GENTLY | Glass Laboratory Jars",' '"inferences": 1,' -- \
  .venv-python/bin/python scripts/replay.py python prompt --compare
check "python 3 --edit" '"result": "KEEP UPRIGHT | Glass Laboratory Jars",' -- \
  .venv-python/bin/python scripts/replay.py python prompt --edit 'KEEP UPRIGHT'
check "python 4 workflow scope" '"scope": "workflow",' '"result": "FRAGILE | Glass Laboratory Jars",' '"result": "HANDLE GENTLY | Glass Laboratory Jars",' '"inferences": 2,' -- \
  .venv-python/bin/python scripts/replay.py python workflow --compare
check "python hook observer.observed" "Visitor information: Orbit opens at 10:30 in Hall B." "ContextPlay events: model" -- \
  .venv-python/bin/python python/prompt.py

# quickstarts/langgraph.md
check "langgraph 1 run unchanged" "Open the survey gate at 06:40." -- \
  .venv-langgraph/bin/python langgraph/standalone/chain.py
check "langgraph 2 observe" "Open the survey gate at 06:40." "ContextPlay langgraph · complete · graph=1, model=2 · dropped=0 · run " -- \
  .venv-langgraph/bin/python scripts/observe.py langgraph langgraph/standalone/chain.py
check "langgraph 3 prompt scope" '"scope": "prompt",' '"result": "Open the survey gate at 06:40.",' '"result": "Close the survey gate at 06:40.",' '"inferences": 1,' -- \
  .venv-langgraph/bin/python scripts/replay.py langgraph prompt --compare
check "langgraph 4 workflow scope" '"scope": "workflow",' '"result": "Open the survey gate at 06:40.",' '"result": "Close the survey gate at 06:40.",' '"inferences": 2,' -- \
  .venv-langgraph/bin/python scripts/replay.py langgraph workflow --compare
check "langgraph hook capture_node" "Visitor information: Orbit opens at 10:30 in Hall B." "ContextPlay events: task" -- \
  .venv-langgraph/bin/python langgraph/prompt.py

# What you just saw: traces per arm and matching candidate digests across scopes.
for track in python langgraph; do
  py=".venv-$track/bin/python"
  "$py" scripts/replay.py "$track" prompt --compare > "$WORK/$track-prompt.json"
  "$py" scripts/replay.py "$track" workflow --compare > "$WORK/$track-workflow.json"
  if [ "$(report "$WORK/$track-prompt.json" baseline trace)" = "['writer']" ] &&
     [ "$(report "$WORK/$track-workflow.json" candidate trace)" = "['root', 'extract', 'writer']" ]; then
    pass "$track traces per arm"
  else
    fail "$track traces per arm"
  fi
  for arm in baseline candidate; do
    if [ "$(report "$WORK/$track-prompt.json" "$arm" writer_request_sha256)" = \
         "$(report "$WORK/$track-workflow.json" "$arm" writer_request_sha256)" ]; then
      pass "$track $arm digest matches across scopes"
    else
      fail "$track $arm digest matches across scopes"
    fi
  done
done

# If something went wrong: the symptoms the pages name.
out="$(env -u CONTEXTPLAY_PLANNER_EXECUTABLE .venv-python/bin/python scripts/replay.py python prompt 2>&1 || true)"
if printf '%s\n' "$out" | grep -qF "Experiment refused."; then
  pass "symptom: replay without planner is refused"
else
  fail "symptom: replay without planner is refused"
fi
.venv-python/bin/python scripts/replay.py python prompt > "$WORK/one-arm.json"
if .venv-python/bin/python -c 'import json, sys; sys.exit(sorted(json.load(open(sys.argv[1]))["arms"]) != ["candidate"])' "$WORK/one-arm.json"; then
  pass "symptom: without --compare only the candidate appears"
else
  fail "symptom: without --compare only the candidate appears"
fi
uv venv -q --python 3.13 "$WORK/bare"
for track in python langgraph; do
  out="$("$WORK/bare/bin/python" scripts/replay.py "$track" prompt --compare 2>&1 || true)"
  if printf '%s\n' "$out" | grep -qF "No module named 'yaml'"; then
    pass "symptom: $track scripts in an interpreter without the requirements"
  else
    fail "symptom: $track scripts in an interpreter without the requirements"
  fi
done
out="$(.venv-python/bin/python scripts/observe.py langgraph langgraph/standalone/chain.py 2>&1 || true)"
if printf '%s\n' "$out" | grep -qF "No package metadata was found for langgraph"; then
  pass "symptom: langgraph observe without the track's requirements"
else
  fail "symptom: langgraph observe without the track's requirements"
fi

if [ "$failures" -gt 0 ]; then
  printf 'wp2: %s failure(s)\n' "$failures"
  exit 1
fi
printf 'wp2: all checks passed\n'
