#!/usr/bin/env bash
# Reproduce every command on the start/ pages in a scratch directory and check the output.
# Network is used for the PyPI install (and the optional planner install). Runs are offline.
set -euo pipefail

root="${CONTEXTPLAY_TUTORIALS_DIR:-$(cd "$(dirname "$0")/.." && pwd)}"
# Optional: without an examples checkout next to this repository, the field-name checks are skipped.
examples="${CONTEXTPLAY_EXAMPLES_DIR:-$(dirname "$root")/contextplay-examples}"
work="${CONTEXTPLAY_VERIFY_DIR:-$(mktemp -d)}"
python="${WP1_PYTHON:-python3}"
mkdir -p "$work"
failures=0

pass() { printf 'PASS %s\n' "$1"; }
fail() { printf 'FAIL %s\n' "$1"; failures=$((failures + 1)); }
skip() { printf 'SKIP %s (%s)\n' "$1" "$2"; }

# expect NAME FILE STRING... : every string must appear in FILE.
expect() {
  local name="$1" file="$2"
  shift 2
  for text in "$@"; do
    if ! grep -Fq -- "$text" "$file"; then
      fail "$name: missing '$text'"
      return
    fi
  done
  pass "$name"
}

# A disposable copy of the files the pages use. Nothing is written in the checkout.
copy="$work/tutorials"
mkdir -p "$copy/start"
cp "$root/tutorial.py" "$root/config.yaml" "$copy/"
cp "$root/start/first_replay.py" "$root/start/first_report.py" "$copy/start/"

# before-you-begin.md: install check
for tool in "python3 --version" "uv --version" "cargo --version" "node --version" "go version" "java -version"; do
  if command -v "${tool%% *}" >/dev/null 2>&1; then
    if $tool >"$work/tool.log" 2>&1; then
      pass "$tool"
    elif grep -Fq "Unable to locate a Java Runtime" "$work/tool.log"; then
      # macOS ships a java stub that exists without a JDK behind it.
      skip "$tool" "not installed"
    else
      fail "$tool"
    fi
  else
    skip "$tool" "not installed"
  fi
done
if "$python" -c 'import sys; raise SystemExit(sys.version_info < (3, 11))'; then
  pass "python is 3.11 or newer ($("$python" --version))"
else
  fail "python is older than 3.11"
fi

# first-replay.md: the three commands, run from the tutorials root
cd "$copy"
if "$python" -m venv .venv-start; then pass "python3 -m venv .venv-start"; else fail "python3 -m venv .venv-start"; fi
if .venv-start/bin/python -m pip install contextplay==0.1.0 >"$work/pip.log" 2>&1; then
  pass "pip install contextplay==0.1.0"
else
  fail "pip install contextplay==0.1.0 (see $work/pip.log)"
fi

.venv-start/bin/python start/first_replay.py >"$work/first.txt" 2>&1 || true
expect "start/first_replay.py" "$work/first.txt" \
  "prompt    baseline   answer            Visitor information: Orbit opens at 10:30 in Hall B." \
  "prompt    candidate  answer            Today: Orbit opens at 10:30 in Hall B." \
  "workflow  baseline   research, answer  Visitor information: Orbit opens at 10:30 in Hall B." \
  "workflow  candidate  research, answer  Today: Orbit opens at 10:30 in Hall B." \
  "Answer request matches across scopes: yes" \
  "Release unchanged: yes"

# before-you-begin.md: the SDK check, run after the install
.venv-start/bin/python -c 'from importlib.metadata import version; print("sdk", version("contextplay"))' \
  >"$work/sdk.txt" 2>&1 || true
expect "sdk version check" "$work/sdk.txt" "sdk 0.1.0"

# make-your-own-edit.md: unchanged run, your own wording, a field the release does not have
.venv-start/bin/python start/first_report.py >"$work/unchanged.txt" 2>&1 || true
expect "first_report.py unchanged" "$work/unchanged.txt" "Visitor information: Orbit opens at 10:30 in Hall B."
if [ "$(wc -l <"$work/unchanged.txt")" -eq 1 ]; then pass "first_report.py unchanged prints one line"; else fail "first_report.py unchanged prints one line"; fi
(.venv-start/bin/python start/first_report.py prompt "Welcome: " | grep '"result"') >"$work/welcome.txt" 2>&1 || true
expect "first_report.py prompt \"Welcome: \"" "$work/welcome.txt" \
  '    "result": "Visitor information: Orbit opens at 10:30 in Hall B.",' \
  '    "result": "Welcome: Orbit opens at 10:30 in Hall B.",'
(.venv-start/bin/python start/first_report.py prompt "Today: " tone 2>&1 | tail -n 1) >"$work/tone.txt" || true
expect "first_report.py unknown field" "$work/tone.txt" "ValueError: unknown step or field"

# full-report.md: the full report in prompt scope, then the grep in workflow scope
.venv-start/bin/python start/first_report.py prompt >"$work/report-prompt.json" 2>&1 || true
expect "first_report.py prompt" "$work/report-prompt.json" \
  '"scope": "prompt",' '"revision": "' '"step": "answer",' '"inputs": "Orbit opens at 10:30 in Hall B.",' \
  '"prefix": "Visitor information: ",' '"prefix": "Today: ",' '"text": "Orbit opens at 10:30 in Hall B."' \
  '"response": "Today: Orbit opens at 10:30 in Hall B.",' '"release": "' \
  '"result": "Today: Orbit opens at 10:30 in Hall B.",' '"visited": true'
# Per arm, revision equals the call's release; the two arms differ; workflow scope reuses both values.
if .venv-start/bin/python - "$work/report-prompt.json" <<'PY'
import json, subprocess, sys
prompt = json.load(open(sys.argv[1]))
# tutorial.py prints its report on stderr.
tutorial = json.loads(subprocess.run([sys.executable, "tutorial.py"], capture_output=True, text=True, check=True).stderr)
assert tutorial["release"] == prompt["baseline"]["revision"]
full = json.loads(subprocess.run(
    [sys.executable, "start/first_report.py", "workflow"], capture_output=True, text=True, check=True).stdout)
for arm in ("baseline", "candidate"):
    assert all(call["release"] == prompt[arm]["revision"] for call in prompt[arm]["calls"])
    assert full[arm]["revision"] == prompt[arm]["revision"]
    assert full[arm]["calls"][-1]["request"] == prompt[arm]["calls"][-1]["request"]
    assert len(prompt[arm]["revision"]) == 64
assert prompt["baseline"]["revision"] != prompt["candidate"]["revision"]
PY
then pass "full report digests, release and answer request match the page"; else fail "full report digests, release and answer request match the page"; fi
(.venv-start/bin/python start/first_report.py workflow | grep -E '"(scope|step|result)"') >"$work/report-wf.txt" 2>&1 || true
cat >"$work/report-wf.expected" <<'TXT'
    "scope": "workflow",
        "step": "research",
        "step": "answer",
    "result": "Visitor information: Orbit opens at 10:30 in Hall B.",
    "scope": "workflow",
        "step": "research",
        "step": "answer",
    "result": "Today: Orbit opens at 10:30 in Hall B.",
TXT
if cmp -s "$work/report-wf.txt" "$work/report-wf.expected"; then
  pass "first_report.py workflow grep"
else
  fail "first_report.py workflow grep (see $work/report-wf.txt)"
fi

# first-replay.md step 3 and read-the-report.md: tutorial.py in both orders
.venv-start/bin/python tutorial.py >"$work/tutorial.txt" 2>&1 || true
.venv-start/bin/python tutorial.py --workflow-first >"$work/tutorial-wf.txt" 2>&1 || true
for out in tutorial.txt tutorial-wf.txt; do
  expect "tutorial.py ($out)" "$work/$out" \
    '"answer": "Visitor information: Orbit opens at 10:30 in Hall B."' \
    '"answer": "Today: Orbit opens at 10:30 in Hall B."' \
    '"tampered_input": "rejected before inference"' \
    '"request_sha256": ' '"release": ' '"prompt_steps": [' '"workflow_steps": ['
done
if cmp -s "$work/tutorial.txt" "$work/tutorial-wf.txt"; then
  pass "tutorial.py prints the same report in both orders"
else
  fail "tutorial.py reports differ between orders"
fi

# before-you-begin.md: the planner check. The planner is also used by the launcher check below.
planner="${CONTEXTPLAY_PLANNER_EXECUTABLE:-}"
if [ -z "$planner" ] && command -v cargo >/dev/null 2>&1; then
  if cargo install -q --locked contextplay-plan --version 0.1.0 --root "$work/plan" >"$work/cargo.log" 2>&1; then
    planner="$work/plan/bin/contextplay-plan"
  fi
fi
if [ -z "$planner" ]; then
  skip "planner ready check" "no planner and no cargo"
else
  CONTEXTPLAY_PLANNER_EXECUTABLE="$planner" \
    bash -c 'test -x "$CONTEXTPLAY_PLANNER_EXECUTABLE" && echo "planner ready"' >"$work/planner.txt" 2>&1 || true
  expect "planner ready check" "$work/planner.txt" "planner ready"
fi

# read-the-report.md: field names by tool, from source and from real runs
if [ -d "$examples" ]; then
  expect "lab field names in source" "$examples/lab/experiment.py" \
    '"steps"' '"answer"' '"answer_request"' '"catalog_reads"' '"messages_staged"' '"provider_evidence"' '"scope"' '"release"'
  expect "launcher field names in source" "$examples/scripts/replay.py" \
    '"trace"' '"result"' '"writer_request_sha256"' '"inferences"' '"budget"' '"target"' '"scope"' '"release"'
  expect "lab config spelling" "$examples/python/config.yaml" "prefix:" "draft:"
  expect "launcher config spelling" "$examples/python/standalone/replay.yaml" "base:" "draft:"
  expect "tutorial config spelling" "$root/config.yaml" "release_prefix:" "draft_prefix:"

  mkdir -p "$work/lab"
  cp -r "$examples" "$work/lab/examples"
  (cd "$work/lab" && "$copy/.venv-start/bin/python" -m examples.runner python team --scope workflow --compare) \
    >"$work/lab.json" 2>&1 || true
  expect "museum lab report fields" "$work/lab.json" \
    '"scope": "workflow"' '"steps": ["research", "answer"]' '"answer_request": ' '"release": ' \
    '"provider_evidence": "complete"'

  launcher_python="$copy/.venv-start/bin/python"
  if [ -z "$planner" ]; then
    skip "replay launcher report fields" "no planner and no cargo"
  elif ! "$launcher_python" -c 'import sys; raise SystemExit(sys.version_info < (3, 12))'; then
    skip "replay launcher report fields" "launcher needs CPython 3.12+"
  else
    (cd "$work/lab/examples" && CONTEXTPLAY_PLANNER_EXECUTABLE="$planner" \
      "$launcher_python" scripts/replay.py python workflow --compare) >"$work/launcher.json" 2>&1 || true
    expect "replay launcher report fields" "$work/launcher.json" \
      '"scope": "workflow"' '"trace": [' '"result": "HANDLE GENTLY | Glass Laboratory Jars"' \
      '"writer_request_sha256": ' '"release": ' '"budget": ' '"target": "visited"'
  fi
else
  skip "field names by tool" "examples checkout not found at $examples"
fi

# The SVGs used by the start pages
for svg in learning-path observe-vs-replay; do
  file="$root/brand/$svg.svg"
  if "$python" -c 'import sys, xml.etree.ElementTree as E; E.parse(sys.argv[1])' "$file" \
    && grep -Fq 'role="img"' "$file" && grep -Fq '<title id="title">' "$file" && grep -Fq '<desc id="desc">' "$file" \
    && [ "$(wc -c <"$file")" -lt 6144 ]; then
    pass "brand/$svg.svg"
  else
    fail "brand/$svg.svg"
  fi
done

if [ "$failures" -gt 0 ]; then
  printf '%d check(s) failed. Logs in %s\n' "$failures" "$work"
  exit 1
fi
printf 'All WP1 checks passed. Logs in %s\n' "$work"
