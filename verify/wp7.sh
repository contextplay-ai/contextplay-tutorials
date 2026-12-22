#!/usr/bin/env bash
# Reproduce each symptom in reference/troubleshooting.md and check its fix.
# Writes only inside a scratch directory. Installs need network access; runs are offline.
set -euo pipefail

TUT=${CONTEXTPLAY_TUTORIALS_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}
EX=${CONTEXTPLAY_EXAMPLES_DIR:-$(dirname "$TUT")/contextplay-examples}
CORE_SRC=${CONTEXTPLAY_CORE_DIR:-$(dirname "$TUT")/contextplay}
# need_dir SCRIPT NAME DIR VAR: stop with a clear message when a checkout is missing.
need_dir() {
  if [ ! -d "$3" ]; then
    echo "$1: no $2 checkout at $3. Clone it next to this repository or set $4." >&2
    exit 2
  fi
}
need_dir wp7 contextplay-examples "$EX" CONTEXTPLAY_EXAMPLES_DIR
need_dir wp7 contextplay "$CORE_SRC" CONTEXTPLAY_CORE_DIR
WORK="${CONTEXTPLAY_VERIFY_DIR:-$(mktemp -d)}/wp7"
mkdir -p "$WORK"
echo "wp7 scratch: $WORK"

pass=0 fail=0 skip=0
OUT="" RC=0
ok()   { echo "PASS $1"; pass=$((pass + 1)); }
bad()  { echo "FAIL $1"; fail=$((fail + 1)); printf '%s\n' "$OUT" | tail -n 8 | sed 's/^/     | /'; }
skp()  { echo "SKIP $1"; skip=$((skip + 1)); }
run()  { OUT=$("$@" 2>&1) && RC=0 || RC=$?; }
# expect NAME TEXT: the last run printed TEXT.
expect() { if printf '%s\n' "$OUT" | grep -qF -- "$2"; then ok "$1"; else bad "$1"; fi; }
# expect_rc NAME CODE TEXT: the last run exited with CODE and printed TEXT.
expect_rc() {
  if [ "$RC" = "$2" ] && printf '%s\n' "$OUT" | grep -qF -- "$3"; then ok "$1"; else bad "$1 (exit $RC)"; fi
}
have() { command -v "$1" >/dev/null 2>&1; }

REFUSED='Experiment refused. Check the pinned script, dependencies, planner, inputs and budget.'
ORBIT_TODAY='Today: Orbit opens at 10:30 in Hall B.'
ORBIT_BASE='Visitor information: Orbit opens at 10:30 in Hall B.'

# 0. Page structure: the anchor contract and the SVG rules this package owns.
run python3 - "$TUT" <<'PY'
import re, sys, pathlib, xml.dom.minidom
root = pathlib.Path(sys.argv[1])
def anchors(path):
    return {re.sub(r"[^a-z0-9 -]", "", h.lower()).replace(" ", "-")
            for h in re.findall(r"^#{1,3} (.+)$", (root / path).read_text(), re.M)}
need = {
    "reference/glossary.md": "arm baseline binding budget candidate context digest draft edit evidence handoff lesson observation planner profile prompt-scope release replay saved-input scope staged-message track workflow-scope",
    "reference/troubleshooting.md": "experiment-refused no-module-named-examples no-module-named-pip init-needs-an-empty-directory port-8417-in-use package-version-mismatch runtime-mismatch package-missing only-one-answer yaml-validation-error planner-not-found wrong-python adk-and-crewai-conflict java-version node-cannot-find-contextplay windows",
}
missing = [f"{p}#{a}" for p, names in need.items() for a in names.split() if a not in anchors(p)]
for page in ["glossary", "troubleshooting", "faq", "what-next"]:
    text = (root / f"reference/{page}.md").read_text()
    inside = False
    for line in text.splitlines():
        if line.startswith("```"):
            if not inside and line.strip() == "```":
                missing.append(f"unlabeled-fence:{page}")
            inside = not inside
    if "\u2014" in text or "> [!" in text or inside:
        missing.append(f"style:{page}")
svg = xml.dom.minidom.parse(str(root / "brand/scope-ladder.svg")).documentElement
if svg.getAttribute("role") != "img" or not svg.getElementsByTagName("title") or not svg.getElementsByTagName("desc"):
    missing.append("svg:a11y")
print("missing:", missing) if missing else print("contract ok")
PY
expect "anchor contract, style and SVG accessibility" "contract ok"

# 1. Examples checkout: no pip in a uv environment, package missing, version mismatch.
if ! have uv; then
  skp "examples checks (needs uv)"
else
  rm -rf "$WORK/examples"
  cp -r "$EX" "$WORK/examples"
  cd "$WORK/examples"
  uv venv -q --python 3.13 .venv-demo
  run .venv-demo/bin/python -m pip install contextplay==0.1.0
  expect_rc "no-module-named-pip: symptom" 1 "No module named pip"
  run uv pip install --python .venv-demo/bin/python contextplay==0.1.0
  run .venv-demo/bin/python -c 'from contextplay import Edit, Experiment; print("sdk ok")'
  expect "no-module-named-pip: fix with uv pip" "sdk ok"

  run .venv-demo/bin/python scripts/observe.py langgraph langgraph/standalone/team.py
  expect_rc "package-missing: standalone symptom" 2 "Observation setup failed before execution: No package metadata was found for langgraph"
  uv pip install -q --python .venv-demo/bin/python langgraph==1.2.25
  run .venv-demo/bin/python scripts/observe.py langgraph langgraph/standalone/team.py
  expect_rc "package-version-mismatch: standalone symptom" 2 "Observation setup failed before execution: langgraph 1.2.25 differs from the profile pin 1.3.3"
  run uv pip install --python .venv-demo/bin/python -r langgraph/standalone/requirements.txt
  run .venv-demo/bin/python scripts/observe.py langgraph langgraph/standalone/team.py
  expect "package-version-mismatch: fix restores observation" "ContextPlay langgraph · complete · graph=1, model=3, tool=1"

  # 2. Replay: refused without a planner, then fixed with the registry planner.
  run env -u CONTEXTPLAY_PLANNER_EXECUTABLE .venv-demo/bin/python scripts/replay.py langgraph prompt --compare
  expect_rc "experiment-refused: symptom without CONTEXTPLAY_PLANNER_EXECUTABLE" 2 "$REFUSED"
  PLAN_ROOT="$WORK/contextplay-plan"
  if have cargo; then
    run cargo install --locked contextplay-plan --version 0.1.0 --root "$PLAN_ROOT"
    export CONTEXTPLAY_PLANNER_EXECUTABLE="$PLAN_ROOT/bin/contextplay-plan"
    run .venv-demo/bin/python scripts/replay.py langgraph prompt --compare
    expect "experiment-refused: fix, baseline answer" "Open the survey gate at 06:40."
    expect "experiment-refused: fix, candidate answer" "Close the survey gate at 06:40."

    run .venv-demo/bin/python scripts/replay.py langgraph prompt
    printf '%s\n' "$OUT" > "$WORK/one.json"
    run python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); print("arms", sorted(d["arms"]), "budget", d["budget"])' "$WORK/one.json"
    expect "only-one-answer: symptom" "arms ['candidate'] budget 1"
    run .venv-demo/bin/python scripts/replay.py langgraph prompt --compare
    printf '%s\n' "$OUT" > "$WORK/two.json"
    run python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); print("arms", sorted(d["arms"]), "budget", d["budget"])' "$WORK/two.json"
    expect "only-one-answer: fix with --compare" "arms ['baseline', 'candidate'] budget 2"

    run env CONTEXTPLAY_PLANNER_EXECUTABLE="$WORK/missing/contextplay-plan" .venv-demo/bin/python scripts/replay.py langgraph prompt --compare
    expect_rc "planner-not-found: symptom" 2 "$REFUSED"
    run env CONTEXTPLAY_PLANNER_EXECUTABLE="$WORK/missing/contextplay-plan" bash -c 'ls -l "$CONTEXTPLAY_PLANNER_EXECUTABLE"'
    expect "planner-not-found: ls shows the missing file" "No such file or directory"
    run bash -c 'ls -l "$CONTEXTPLAY_PLANNER_EXECUTABLE"'
    expect "planner-not-found: ls shows the installed file" "contextplay-plan"
  else
    skp "experiment-refused fix, only-one-answer, planner-not-found (needs cargo)"
  fi

  # 3. Wrong Python: the examples scripts need CPython 3.12 or newer.
  if uv venv -q --python 3.11 "$WORK/py311" 2>/dev/null; then
    uv pip install -q --python "$WORK/py311/bin/python" contextplay==0.1.0
    run "$WORK/py311/bin/python" scripts/observe.py langgraph langgraph/standalone/team.py
    expect_rc "wrong-python: observe on 3.11" 2 "observe.py: error: Use CPython 3.12 or later for script observation"
    run "$WORK/py311/bin/python" scripts/replay.py langgraph prompt --compare
    expect_rc "wrong-python: replay on 3.11" 2 "$REFUSED"
  else
    skp "wrong-python (needs Python 3.11)"
  fi

  # 4. ADK and CrewAI: one environment moves shared packages; separate environments install cleanly.
  uv venv -q --python 3.13 "$WORK/dry"
  run uv pip install --dry-run --python "$WORK/dry/bin/python" -r adk/standalone/requirements.txt contextplay==0.1.0
  adk_pyd=$(printf '%s\n' "$OUT" | grep -oE ' pydantic==[0-9.]+' || true)
  run uv pip install --dry-run --python "$WORK/dry/bin/python" -r adk/standalone/requirements.txt -r crewai/standalone/requirements.txt contextplay==0.1.0
  both_pyd=$(printf '%s\n' "$OUT" | grep -oE ' pydantic==[0-9.]+' || true)
  OUT="adk alone:$adk_pyd, adk with crewai:$both_pyd"
  if [ -n "$adk_pyd" ] && [ -n "$both_pyd" ] && [ "$adk_pyd" != "$both_pyd" ]; then
    ok "adk-and-crewai-conflict: shared pydantic moves ($OUT)"
  else
    bad "adk-and-crewai-conflict: shared pydantic moves"
  fi
  uv venv -q --python 3.13 .venv-adk
  run uv pip install --python .venv-adk/bin/python -r adk/standalone/requirements.txt contextplay==0.1.0
  run uv pip show --python .venv-adk/bin/python google-adk
  expect "adk-and-crewai-conflict: ADK environment" "Version: 2.16.1"
  uv venv -q --python 3.13 .venv-crewai
  run uv pip install --python .venv-crewai/bin/python -r crewai/standalone/requirements.txt contextplay==0.1.0
  run uv pip show --python .venv-crewai/bin/python crewai
  expect "adk-and-crewai-conflict: CrewAI environment" "Version: 1.15.52"
fi

# 5. Core main with examples mounted: lab module names, lab failures, YAML.
if ! have uv; then
  skp "core checks (needs uv)"
else
  rm -rf "$WORK/core"
  mkdir -p "$WORK/core"
  tar -C "$CORE_SRC" --exclude=./target --exclude=./.venv --exclude=./tmp -cf - . | tar -C "$WORK/core" -xf -
  if [ ! -f "$WORK/core/examples/runner.py" ]; then
    rm -rf "$WORK/core/examples"
    cp -r "$EX" "$WORK/core/examples"
  fi
  cd "$WORK/core"
  uv sync -q --locked --python 3.13

  run .venv/bin/python -m examples.python.api prompt
  expect_rc "no-module-named-examples: api module on core main" 1 "No module named examples.python.api"
  run .venv/bin/python -m examples.runner python prompt
  expect "no-module-named-examples: fix with examples.runner" "$ORBIT_TODAY"
  run bash -c 'cd / && "$0" -m examples.runner python prompt' "$WORK/core/.venv/bin/python"
  expect "no-module-named-examples: outside the root" "No module named 'examples'"
  mkdir -p "$WORK/empty-submodule/examples"
  run bash -c 'cd "$1" && "$0" -m examples.runner python prompt' "$WORK/core/.venv/bin/python" "$WORK/empty-submodule"
  expect "no-module-named-examples: empty submodule" "No module named examples.runner"

  if .venv/bin/python -c 'import langchain' 2>/dev/null; then
    skp "package-missing: lab symptom (langchain already in the core environment)"
  else
    run .venv/bin/python -m examples.runner langchain team --scope workflow --compare
    expect "package-missing: lab symptom" "workflow: package_missing"
    run .venv/bin/python -m examples.matrix langchain
    expect "package-missing: matrix reason" '"reason": "package_missing"'
  fi

  cp examples/python/config.yaml "$WORK/lab-config.yaml"
  sed 's/^opening: "10:30"/opening: 10:30/' "$WORK/lab-config.yaml" > examples/python/config.yaml
  run .venv/bin/python -m examples.runner python prompt
  expect "yaml-validation-error: lab symptom" "validation error for Exhibit"
  expect "yaml-validation-error: lab value" "Input should be a valid string [type=string_type, input_value=630, input_type=int]"
  cp "$WORK/lab-config.yaml" examples/python/config.yaml

  sed 's/^opening: "10:30"/opening: 10:30/' "$TUT/config.yaml" > "$WORK/tutorial-bad.yaml"
  run bash -c 'cd "$1" && "$0" tutorial.py --config "$2"' "$WORK/core/.venv/bin/python" "$TUT" "$WORK/tutorial-bad.yaml"
  expect "yaml-validation-error: tutorial symptom" "1 validation error for LessonConfig"
  expect "yaml-validation-error: tutorial value" "input_value=630"
  run bash -c 'cd "$1" && "$0" tutorial.py --config config.yaml' "$WORK/core/.venv/bin/python" "$TUT"
  expect "yaml-validation-error: fix with the quoted file" "$ORBIT_BASE"

  uv venv -q --python 3.13 tmp/museum-older
  uv pip install -q --python tmp/museum-older/bin/python -e . langgraph==1.2.25
  run tmp/museum-older/bin/python -m examples.runner langgraph team --scope workflow
  expect "package-version-mismatch: lab symptom" "workflow: package_version_mismatch"

  if uv venv -q --python 3.14 tmp/museum-314 2>/dev/null; then
    uv pip install -q --python tmp/museum-314/bin/python -e .
    run tmp/museum-314/bin/python -m examples.runner langchain team --scope workflow --compare
    expect "runtime-mismatch: symptom on 3.14" "workflow: runtime_mismatch"
    run tmp/museum-314/bin/python -m examples.runner langchain team --scope prompt --compare
    expect "runtime-mismatch: prompt scope still runs" "$ORBIT_TODAY"
  else
    skp "runtime-mismatch symptom (needs Python 3.14)"
  fi
  uv venv -q --python 3.13 tmp/museum
  run uv pip install --python tmp/museum/bin/python -e . -r examples/langchain/requirements.txt
  run tmp/museum/bin/python -m examples.runner langchain team --scope workflow --compare
  expect "runtime-mismatch: fix, candidate answer" "$ORBIT_TODAY"
  expect "runtime-mismatch: fix, catalog read" '"catalog_reads": 1'
  expect "runtime-mismatch: fix, staged message" '"messages_staged": 1'

  # 6. Java client build.
  # The macOS java stub exits non-zero without a JDK.
  if have java && have javac && java -version >/dev/null 2>&1; then
    jv=$(java -version 2>&1 | grep -oE 'version "[0-9]+' | grep -oE '[0-9]+$' || echo 0)
    if [ "$jv" -ge 25 ]; then
      run .venv/bin/python scripts/package-clients.py --output tmp/client-demo
      run java -cp tmp/client-demo/contextplay-jvm.jar examples/jvm/Museum.java team
      expect "java-version: build and run with JDK $jv" "$ORBIT_TODAY"
    else
      run .venv/bin/python scripts/package-clients.py --output tmp/client-demo
      expect "java-version: symptom with JDK $jv" "error: release version 25 not supported"
      skp "java (needs JDK 25)"
    fi
  else
    skp "java (needs JDK 25)"
  fi
fi

# 7. Studio CLI: init and serve.
CLI=${CONTEXTPLAY_BIN:-$(command -v contextplay || true)}
if [ -z "$CLI" ]; then
  skp "studio (no contextplay binary on PATH; set CONTEXTPLAY_BIN)"
else
  mkdir -p "$WORK/not-empty" && echo "synthetic" > "$WORK/not-empty/notes.txt"
  run bash -c 'cd "$1" && "$0" init' "$CLI" "$WORK/not-empty"
  expect_rc "init-needs-an-empty-directory: symptom" 1 '{"code":"CLI_ERROR","message":"Run contextplay init in an empty directory"}'
  rm -rf "$WORK/contextplay-demo"
  run bash -c 'mkdir "$1" && cd "$1" && "$0" init' "$CLI" "$WORK/contextplay-demo"
  expect "init-needs-an-empty-directory: fix" '"status":"initialized"'
  cd "$WORK/contextplay-demo"
  python3 -m venv .venv
  .venv/bin/python -m pip install -q --disable-pip-version-check 'contextplay[worker]==0.1.0'
  python3 -m http.server 8417 --bind 127.0.0.1 >/dev/null 2>&1 &
  holder=$!
  sleep 1
  run timeout 20 "$CLI" serve
  # Linux reports 98 and macOS 48. The page must give the reader of either system their code.
  errno=98
  if [ "$(uname -s)" = Darwin ]; then errno=48; fi
  expect "port-8417-in-use: symptom" "{\"code\":\"CLI_ERROR\",\"message\":\"Address already in use (os error $errno)\"}"
  OUT=$(cat "$TUT/reference/troubleshooting.md")
  expect "port-8417-in-use: page gives code $errno" "(os error $errno)"
  kill "$holder" 2>/dev/null || true
  "$CLI" serve --listen 127.0.0.1:8418 > "$WORK/serve.log" 2>&1 &
  server=$!
  code=000
  for _ in $(seq 1 20); do
    code=$(curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:8418/ || true)
    [ "$code" = 200 ] && break
    sleep 1
  done
  kill "$server" 2>/dev/null || true
  wait "$server" 2>/dev/null || true
  OUT="$(cat "$WORK/serve.log") http=$code"
  expect "port-8417-in-use: fix with --listen" "ContextPlay at http://127.0.0.1:8418"
  expect "port-8417-in-use: page loads" "http=200"
fi

# 8. Node.js package resolution.
if have node && have npm; then
  rm -rf "$WORK/node-app"
  mkdir -p "$WORK/node-app"
  cd "$WORK/node-app"
  printf 'import { Experiment } from "contextplay";\nconsole.log(typeof Experiment);\n' > experiment.mjs
  run node experiment.mjs
  expect "node-cannot-find-contextplay: symptom" "Cannot find package 'contextplay' imported from"
  run npm install contextplay@0.1.0
  run node experiment.mjs
  expect "node-cannot-find-contextplay: fix" "function"
else
  skp "node (needs Node.js 20+)"
fi

skp "windows (not verified here)"

echo "wp7: $pass PASS, $fail FAIL, $skip SKIP"
[ "$fail" -eq 0 ]
