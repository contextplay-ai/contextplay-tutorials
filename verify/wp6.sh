#!/usr/bin/env bash
# Reproduce every command in playbook/ and check the output each page shows.
# Plays 1 to 5 run in a fresh clone of contextplay-examples, or in a scratch copy of a
# local checkout when CONTEXTPLAY_VERIFY_CLONE=0. Play 6 runs only when a contextplay
# binary is on PATH. Nothing is written inside a checkout or in the real $HOME.
#
# Environment:
#   CONTEXTPLAY_VERIFY_CLONE=1 (default)  git clone, as the page does
#   CONTEXTPLAY_VERIFY_CLONE=0            copy CONTEXTPLAY_EXAMPLES_DIR instead
#   CONTEXTPLAY_EXAMPLES_DIR              local examples checkout for the copy
#                                         (default: contextplay-examples next to this repository)
#   CONTEXTPLAY_PLANNER_EXECUTABLE        reuse an installed planner ("run only the export line")
#   CONTEXTPLAY_VERIFY_DIR                scratch folder (default: a new temporary folder)
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
EXAMPLES_DIR=${CONTEXTPLAY_EXAMPLES_DIR:-$(dirname "$ROOT")/contextplay-examples}
CLONE_FOR_REAL=${CONTEXTPLAY_VERIFY_CLONE:-1}
WORK=${CONTEXTPLAY_VERIFY_DIR:-$(mktemp -d)}
mkdir -p "$WORK"
WORK=$(cd "$WORK" && pwd)
LOG="$WORK/wp6-logs"
mkdir -p "$LOG"
fails=0

pass() { echo "PASS $1"; }
fail() { echo "FAIL $1"; fails=$((fails + 1)); }
skip() { echo "SKIP $1"; }

# check LABEL FILE EXPECTED... : every expected string must appear in FILE.
check() {
  local label=$1 file=$2
  shift 2
  local s
  for s in "$@"; do
    if ! grep -qF -- "$s" "$file"; then
      fail "$label (missing: $s, see $file)"
      return 0
    fi
  done
  pass "$label"
}

for tool in uv python3; do
  if ! command -v "$tool" > /dev/null; then
    skip "playbook plays 1 to 5 ($tool not found)"
    exit 0
  fi
done

# Set up once (playbook/README.md).
CLONE="$WORK/contextplay-examples"
rm -rf "$CLONE"
if [ "$CLONE_FOR_REAL" = 0 ]; then
  if [ ! -d "$EXAMPLES_DIR/langgraph/standalone" ]; then
    echo "wp6: no examples checkout at $EXAMPLES_DIR. Set CONTEXTPLAY_EXAMPLES_DIR, or unset CONTEXTPLAY_VERIFY_CLONE to clone." >&2
    exit 2
  fi
  cp -r "$EXAMPLES_DIR" "$CLONE"
  rm -rf "$CLONE"/.venv* "$CLONE/.contextplay-plan"
  pass "setup: local copy of $EXAMPLES_DIR (CONTEXTPLAY_VERIFY_CLONE=0)"
else
  if (cd "$WORK" && git clone -q https://github.com/contextplay-ai/contextplay-examples.git) > "$LOG/clone.txt" 2>&1; then
    pass "setup: git clone contextplay-examples"
  else
    fail "setup: git clone contextplay-examples (see $LOG/clone.txt)"
    exit 1
  fi
fi
cd "$CLONE"
uv venv -q --python 3.13 .venv-demo
uv pip install -q --python .venv-demo/bin/python -r langgraph/standalone/requirements.txt contextplay==0.1.0
pass "setup: environment with contextplay==0.1.0 and LangGraph pins"

# The page installs into "$HOME/.contextplay-plan"; a scratch folder stands in for $HOME.
PLAN_HOME="$WORK/home"
mkdir -p "$PLAN_HOME"
if [ -n "${CONTEXTPLAY_PLANNER_EXECUTABLE:-}" ] && [ -x "$CONTEXTPLAY_PLANNER_EXECUTABLE" ]; then
  pass "setup: planner already installed, export line only ($CONTEXTPLAY_PLANNER_EXECUTABLE)"
  have_planner=1
elif command -v cargo > /dev/null; then
  cargo install -q --locked contextplay-plan --version 0.1.0 --root "$PLAN_HOME/.contextplay-plan" > "$LOG/planner.txt" 2>&1 || true
  export CONTEXTPLAY_PLANNER_EXECUTABLE="$PLAN_HOME/.contextplay-plan/bin/contextplay-plan"
  if [ -x "$CONTEXTPLAY_PLANNER_EXECUTABLE" ]; then
    pass "setup: cargo install contextplay-plan 0.1.0"
    have_planner=1
  else
    fail "setup: cargo install contextplay-plan 0.1.0 (see $LOG/planner.txt)"
    have_planner=0
  fi
else
  skip "setup: planner install (cargo not found)"
  have_planner=0
fi

PY=.venv-demo/bin/python

# Play 1: find the call that owns the wording.
$PY langgraph/standalone/team.py > "$LOG/p1-team.txt" 2>&1 || true
check "play 1.1 team.py unchanged" "$LOG/p1-team.txt" "Field dispatch for North Pier: low tide at 06:40."
$PY scripts/observe.py --out team.json langgraph langgraph/standalone/team.py > "$LOG/p1-observe.txt" 2>&1 || true
check "play 1.2 observe team.py" "$LOG/p1-observe.txt" "Field dispatch for North Pier: low tide at 06:40." "ContextPlay langgraph · complete · graph=1, model=3, tool=1 · dropped=0 · run "
$PY -c 'import json; print([e["kind"] for e in json.load(open("team.json"))["events"]])' > "$LOG/p1-order.txt" 2>&1 || true
check "play 1.3 entry order" "$LOG/p1-order.txt" "['graph', 'model', 'tool', 'model', 'model']"
grep -qF 'dispatch=True' langgraph/standalone/team.py && grep -qF 'Field dispatch for North Pier: ' langgraph/standalone/team.py \
  && pass "play 1.4 dispatch model owns the wording" || fail "play 1.4 dispatch model owns the wording"
$PY scripts/observe.py langgraph langgraph/standalone/chain.py > "$LOG/p1-chain.txt" 2>&1 || true
check "play 1.5 observe chain.py" "$LOG/p1-chain.txt" "Open the survey gate at 06:40." "ContextPlay langgraph · complete · graph=1, model=2 · dropped=0 · run "
grep -qF 'binding: langgraph/writer' langgraph/standalone/replay.yaml && grep -qF 'base: Open the survey gate' langgraph/standalone/replay.yaml \
  && pass "play 1.5 profile binding and release value" || fail "play 1.5 profile binding and release value"
$PY scripts/observe.py --out team.json langgraph langgraph/standalone/team.py > "$LOG/p1-exists.txt" 2>&1 || true
check "play 1 observer refuses an existing report" "$LOG/p1-exists.txt" "Observation setup failed before execution"
rm -f team.json

if [ "$have_planner" = 1 ]; then
  # Play 2: try the edit on one call.
  $PY langgraph/standalone/chain.py > "$LOG/p2-chain.txt" 2>&1 || true
  check "play 2.1 chain.py unchanged" "$LOG/p2-chain.txt" "Open the survey gate at 06:40."
  $PY scripts/replay.py langgraph prompt --compare > prompt.json 2> "$LOG/p2-replay.err" || true
  $PY -c 'import json; r = json.load(open("prompt.json")); print(r["scope"], r["budget"]); [print(k, a["result"], a["trace"], a["inferences"]) for k, a in r["arms"].items()]' > "$LOG/p2-arms.txt" 2>&1 || true
  check "play 2.2-2.3 prompt scope arms" "$LOG/p2-arms.txt" "prompt 2" \
    "baseline Open the survey gate at 06:40. ['writer'] 1" "candidate Close the survey gate at 06:40. ['writer'] 1"
  $PY scripts/replay.py langgraph prompt --edit 'Lock the survey gate' --compare > lock.json 2> "$LOG/p2-lock.err" || true
  $PY -c 'import json; print(json.load(open("lock.json"))["arms"]["candidate"]["result"])' > "$LOG/p2-lock.txt" 2>&1 || true
  check "play 2.4 own wording" "$LOG/p2-lock.txt" "Lock the survey gate at 06:40."
  rm -f lock.json
  $PY -c 'import json; a = json.load(open("prompt.json"))["arms"]; print(a["baseline"]["writer_request_sha256"] != a["candidate"]["writer_request_sha256"])' > "$LOG/p2-digest.txt" 2>&1 || true
  check "play 2 check: arm request digests differ" "$LOG/p2-digest.txt" "True"
  (unset CONTEXTPLAY_PLANNER_EXECUTABLE; $PY scripts/replay.py langgraph prompt --compare) > "$LOG/p2-noplanner.txt" 2>&1 || true
  check "play 2 refusal without planner" "$LOG/p2-noplanner.txt" "Experiment refused. Check the pinned script, dependencies, planner, inputs and budget."

  # Play 3: run the full workflow.
  $PY scripts/replay.py langgraph workflow --compare > workflow.json 2> "$LOG/p3-replay.err" || true
  $PY -c 'import json; r = json.load(open("workflow.json")); print(r["scope"], r["budget"]); [print(k, a["result"], a["trace"], a["inferences"]) for k, a in r["arms"].items()]' > "$LOG/p3-arms.txt" 2>&1 || true
  check "play 3.1-3.2 workflow scope arms" "$LOG/p3-arms.txt" "workflow 4" \
    "baseline Open the survey gate at 06:40. ['root', 'extract', 'writer'] 2" \
    "candidate Close the survey gate at 06:40. ['root', 'extract', 'writer'] 2"
  $PY -c 'import json; p, w = (json.load(open(f)) for f in ("prompt.json", "workflow.json")); [print(k, p["arms"][k]["writer_request_sha256"] == w["arms"][k]["writer_request_sha256"]) for k in ("baseline", "candidate")]; print("release", p["release"] == w["release"])' > "$LOG/p3-compare.txt" 2>&1 || true
  check "play 3.3 digests across scopes" "$LOG/p3-compare.txt" "baseline True" "candidate True" "release True"

  # Play 4: change the input, keep the edit.
  $PY scripts/replay.py langgraph prompt --input '17:25' --edit 'Inspect the gate' > evening-prompt.json 2> "$LOG/p4-1.err" || true
  $PY scripts/replay.py langgraph workflow --input 'North Pier low tide: 17:25.' --edit 'Inspect the gate' > evening-workflow.json 2> "$LOG/p4-2.err" || true
  $PY -c 'import json; p, w = (json.load(open(f))["arms"]["candidate"] for f in ("evening-prompt.json", "evening-workflow.json")); print(p["result"]); print(w["result"]); print(p["writer_request_sha256"] == w["writer_request_sha256"])' > "$LOG/p4-evening.txt" 2>&1 || true
  check "play 4.1-4.2 new input in both scopes" "$LOG/p4-evening.txt" "Inspect the gate at 17:25." "True"
  [ "$(grep -cF 'Inspect the gate at 17:25.' "$LOG/p4-evening.txt")" = 2 ] && pass "play 4.2 both candidates" || fail "play 4.2 both candidates"
  $PY scripts/replay.py langgraph workflow --save handoff.json > run.json 2> "$LOG/p4-save.err" || true
  receipt=$($PY -c 'import json; print(json.load(open("run.json"))["saved_sha256"])' 2> /dev/null || true)
  if [ -n "$receipt" ] && grep -qF '"format": "writer-input-v1"' handoff.json && grep -qF '"instruction": "Open the survey gate"' handoff.json && grep -qF '"expires"' handoff.json; then
    pass "play 4.3 save handoff and receipt"
  else
    fail "play 4.3 save handoff and receipt"
  fi
  $PY scripts/replay.py langgraph prompt --saved handoff.json --sha256 "$receipt" --compare > saved-prompt.json 2> "$LOG/p4-4a.err" || true
  $PY scripts/replay.py langgraph workflow --saved handoff.json --sha256 "$receipt" > saved-workflow.json 2> "$LOG/p4-4b.err" || true
  $PY -c 'import json; s = json.load(open("handoff.json")); p, w = (json.load(open(f))["arms"]["candidate"] for f in ("saved-prompt.json", "saved-workflow.json")); print(p["result"], p["trace"]); print(w["result"], w["trace"]); print(p["writer_request_sha256"] == s["candidate_sha256"] == w["writer_request_sha256"])' > "$LOG/p4-saved.txt" 2>&1 || true
  check "play 4.4 replay from saved input" "$LOG/p4-saved.txt" "Close the survey gate at 06:40. ['writer']" \
    "Close the survey gate at 06:40. ['root', 'extract', 'writer']" "True"
  sed 's/06:40/06:41/' handoff.json > changed.json
  $PY scripts/replay.py langgraph prompt --saved changed.json --sha256 "$receipt" > "$LOG/p4-changed.txt" 2>&1 || true
  check "play 4.5 changed file refused" "$LOG/p4-changed.txt" "Experiment refused. Check the pinned script, dependencies, planner, inputs and budget."
  $PY scripts/replay.py langgraph workflow --save handoff.json > "$LOG/p4-resave.txt" 2>&1 || true
  check "play 4 refuses saving to an existing path" "$LOG/p4-resave.txt" "Experiment refused."
  rm evening-prompt.json evening-workflow.json run.json handoff.json changed.json saved-prompt.json saved-workflow.json \
    && [ -f prompt.json ] && [ -f workflow.json ] \
    && pass "play 4.6 clean-up keeps prompt.json and workflow.json" || fail "play 4.6 clean-up"

  # Play 5: decide.
  $PY - prompt.json workflow.json > "$LOG/p5-summary.txt" 2>&1 <<'EOF' || true
import json, sys
prompt, workflow = (json.load(open(path)) for path in sys.argv[1:])
print("binding:", prompt["binding"])
print("same draft in both scopes:", prompt["draft"] == workflow["draft"])
print("same release in both scopes:", prompt["release"] == workflow["release"])
for report in (prompt, workflow):
    for arm, value in report["arms"].items():
        print(report["scope"], arm, "|", value["result"], "|", ", ".join(value["trace"]), "|", value["inferences"], "|", value["target"])
for arm in ("baseline", "candidate"):
    same = prompt["arms"][arm]["writer_request_sha256"] == workflow["arms"][arm]["writer_request_sha256"]
    print(arm, "request matches across scopes:", same)
EOF
  check "play 5.1 summary" "$LOG/p5-summary.txt" "binding: langgraph/writer" "same draft in both scopes: True" \
    "same release in both scopes: True" "prompt baseline | Open the survey gate at 06:40. | writer | 1 | visited" \
    "prompt candidate | Close the survey gate at 06:40. | writer | 1 | visited" \
    "workflow baseline | Open the survey gate at 06:40. | root, extract, writer | 2 | visited" \
    "workflow candidate | Close the survey gate at 06:40. | root, extract, writer | 2 | visited" \
    "baseline request matches across scopes: True" "candidate request matches across scopes: True"
  # The release digest is the profile base, as the page says.
  $PY -c 'import json, yaml; from contextplay import digest; p = yaml.safe_load(open("langgraph/standalone/replay.yaml")); print(json.load(open("prompt.json"))["release"] == digest({p["binding"]: {"instruction": p["base"]}}))' > "$LOG/p5-release.txt" 2>&1 || true
  check "play 5 release digest comes from the profile base" "$LOG/p5-release.txt" "True"
  rm prompt.json workflow.json && pass "play 5.5 clean-up" || fail "play 5.5 clean-up"
  [ -z "$(git status --porcelain 2> /dev/null | grep -v '^?? .venv-demo/$' || true)" ] \
    && pass "playbook leaves the clone clean apart from .venv-demo" || fail "playbook leaves files in the clone: $(git status --porcelain | tr '\n' ' ')"
else
  skip "playbook plays 2 to 5 (no planner: cargo not found)"
fi

# Play 6: take it to the Studio.
if command -v contextplay > /dev/null; then
  contextplay --version > "$LOG/p6-version.txt" 2>&1 || true
  check "play 6.1 contextplay version" "$LOG/p6-version.txt" "contextplay 0.1.0"
  DEMO="$WORK/studio"
  rm -rf "$DEMO"
  mkdir -p "$DEMO"
  cd "$DEMO"
  unset CONTEXTPLAY_URL CONTEXTPLAY_CONFIG CONTEXTPLAY_TOKEN
  mkdir contextplay-demo
  cd contextplay-demo
  contextplay init > "$LOG/p6-init.txt" 2>&1 || true
  check "play 6.2 init" "$LOG/p6-init.txt" '"status":"initialized"'
  python3 -m venv .venv
  .venv/bin/python -m pip install -q 'contextplay[worker]==0.1.0' > "$LOG/p6-pip.txt" 2>&1 || true
  .venv/bin/python -c 'import contextplay' > /dev/null 2>&1 && pass "play 6.2 worker install" || fail "play 6.2 worker install (see $LOG/p6-pip.txt)"
  contextplay replay --dry-run > plan.json 2> "$LOG/p6-plan.err" || true
  .venv/bin/python -c 'import json; p = json.load(open("plan.json")); print(p["scope"], p["inferences"], p["target"]); [print(c["before"], "->", c["after"]) for c in p["changes"]]' > "$LOG/p6-plan.txt" 2>&1 || true
  check "play 6.3 dry run" "$LOG/p6-plan.txt" "prompt 1 slides/title#title.instruction" "Write a descriptive title. -> Write a short title."
  contextplay replay > prompt.json 2> "$LOG/p6-prompt.err" || true
  .venv/bin/python -c 'import json; c = json.load(open("prompt.json"))["candidate"]; print(c["result"], c["trace"])' > "$LOG/p6-prompt.txt" 2>&1 || true
  check "play 6.4 prompt replay" "$LOG/p6-prompt.txt" "Keyboard shortcuts for beginners ['title']"
  contextplay replay --mode workflow --compare > workflow.json 2> "$LOG/p6-workflow.err" || true
  .venv/bin/python -c 'import json; r = json.load(open("workflow.json")); print(r["status"], r["plan"]["inferences"], r["first_divergence"]); [print(k, r[k]["result"]["title"], "|", r[k]["result"]["layout"], "|", r[k]["trace"]) for k in ("baseline", "candidate")]' > "$LOG/p6-workflow.txt" 2>&1 || true
  check "play 6.5 workflow replay" "$LOG/p6-workflow.txt" "completed 4 title" \
    "baseline A practical introduction to keyboard shortcuts for beginners | wrap | ['outline', 'title', 'layout']" \
    "candidate Keyboard shortcuts for beginners | single line | ['outline', 'title', 'layout']"
  if curl -s -o /dev/null http://127.0.0.1:8417/ 2> /dev/null; then
    fail "play 6.6 serve (port 8417 already in use, stop the other server and rerun)"
  else
    contextplay serve > "$LOG/p6-serve.txt" 2>&1 &
    server=$!
    ok=0
    for _ in $(seq 1 30); do
      if curl -fs -o /dev/null http://127.0.0.1:8417/; then ok=1; break; fi
      sleep 1
    done
    root=$(curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:8417/ || true)
    slides=$(curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:8417/slides.html || true)
    kill "$server" 2> /dev/null || true
    wait "$server" 2> /dev/null || true
    if [ "$ok" = 1 ] && [ "$root" = 200 ] && [ "$slides" = 200 ]; then
      check "play 6.6 serve on 127.0.0.1:8417" "$LOG/p6-serve.txt" "ContextPlay at http://127.0.0.1:8417"
    else
      fail "play 6.6 serve (/ $root, /slides.html $slides, see $LOG/p6-serve.txt)"
    fi
  fi
  skip "play 6.7 browser steps (no browser session; page is marked Not verified here)"
else
  skip "studio (no contextplay binary on PATH)"
fi

echo "wp6: $fails failure(s). Logs in $LOG"
[ "$fails" = 0 ]
