#!/usr/bin/env bash
# Verify the offline example files: gallery/catalog.yaml, gallery/offline-files.md and gallery/fixtures.md.
#
# Always: parse the catalog, check every listed path, rating and quoted source against the
# local checkouts, then run each entry that needs no framework. Framework tracks and chain
# replay run only with CONTEXTPLAY_VERIFY_FRAMEWORKS=1. Everything runs offline after installs.
# Nothing is written inside a repository checkout.
set -euo pipefail

here=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
tutorials=${CONTEXTPLAY_TUTORIALS_DIR:-$here}
examples=${CONTEXTPLAY_EXAMPLES_DIR:-$(dirname "$tutorials")/contextplay-examples}
core=${CONTEXTPLAY_CORE_DIR:-$(dirname "$tutorials")/contextplay}
# need_dir SCRIPT NAME DIR VAR: stop with a clear message when a checkout is missing.
need_dir() {
  if [ ! -d "$3" ]; then
    echo "$1: no $2 checkout at $3. Clone it next to this repository or set $4." >&2
    exit 2
  fi
}
need_dir wp5 contextplay-examples "$examples" CONTEXTPLAY_EXAMPLES_DIR
need_dir wp5 contextplay "$core" CONTEXTPLAY_CORE_DIR
frameworks=${CONTEXTPLAY_VERIFY_FRAMEWORKS:-0}
python_version=${CONTEXTPLAY_VERIFY_PYTHON:-3.13}
work=${CONTEXTPLAY_VERIFY_DIR:-$(mktemp -d)}
mkdir -p "$work/wp5"
work=$(cd "$work/wp5" && pwd)
export UV_PYTHON_DOWNLOADS=never
export CREWAI_DISABLE_TELEMETRY=true OTEL_SDK_DISABLED=true CREWAI_TRACING_ENABLED=false
export LANGSMITH_TRACING=false LANGCHAIN_TRACING_V2=false

passes=0
fails=0
skips=0
lists=0

pass() { echo "PASS $1"; passes=$((passes + 1)); }
fail() { echo "FAIL $1"; fails=$((fails + 1)); }
skip() { echo "SKIP $1"; skips=$((skips + 1)); }
list() { echo "LIST $1"; lists=$((lists + 1)); }

# expect NAME EXPECTED LOG: pass when the command's log contains the expected text.
expect() {
  if grep -qF -- "$2" "$3"; then
    pass "$1"
  else
    fail "$1 (expected: $2)"
    tail -n 5 "$3" | sed 's/^/    /'
  fi
}

# run_to LOG DIR COMMAND...: run a command in DIR, keep stdout and stderr in LOG.
run_to() {
  local log=$1 dir=$2
  shift 2
  (cd "$dir" && "$@") </dev/null >"$log" 2>&1 || echo "exit status $?" >>"$log"
}

for dir in "$tutorials" "$examples"; do
  if [ ! -d "$dir" ]; then
    fail "checkout missing: $dir"
    exit 1
  fi
done

# 1. A scratch copy of the examples repository, so every run starts outside the checkout.
cp -r "$examples" "$work/examples"
rm -rf "$work/examples/.git"

# 2. An SDK-only environment (setup A). Network is used here only.
sdk_env() {
  local target=$1
  shift
  if command -v uv >/dev/null 2>&1; then
    uv venv -q --python "$python_version" "$target" &&
      uv pip install -q --python "$target/bin/python" "$@"
  else
    python3 -m venv "$target" &&
      "$target/bin/python" -m pip install -q "$@"
  fi
}
if sdk_env "$work/sdk" contextplay==0.1.0 >"$work/sdk.log" 2>&1; then
  pass "install contextplay==0.1.0"
else
  fail "install contextplay==0.1.0"
  tail -n 5 "$work/sdk.log" | sed 's/^/    /'
  exit 1
fi
sdk=$work/sdk/bin/python

# 3. Catalog checks. Prints one PASS, FAIL or SKIP line per check and writes the run plan,
# one entry per line with fields separated by the unit separator, to entries.tsv.
cat >"$work/catalog_check.py" <<'PY'
import sys
from collections import Counter
from pathlib import Path

import yaml

tutorials, examples, core, plan = (Path(arg) for arg in sys.argv[1:5])
roots = {"contextplay-tutorials": tutorials, "contextplay-examples": examples, "contextplay": core}
catalog_path = tutorials / "gallery/catalog.yaml"
catalog = yaml.safe_load(catalog_path.read_text(encoding="utf-8"))
offline_files = (tutorials / "gallery/offline-files.md").read_text(encoding="utf-8")
fixtures_page = (tutorials / "gallery/fixtures.md").read_text(encoding="utf-8")
entries = catalog["entries"]
TRACKS = ("python", "langgraph", "langchain", "deepagents", "adk", "crewai")
LESSONS = ("prompt", "chain", "tools", "team")
QUICKSTARTS = {"python", "langgraph", "langchain", "deepagents", "adk", "crewai", "node", "go", "java"}
RATING = {"prompt": "Beginner", "chain": "Beginner", "tools": "Intermediate", "team": "Advanced"}
ANCHORS = {"museum": "## Museum", "tide": "## Tide board", "parcel": "## Parcel", "inventory": "## Inventory",
           "release-notes": "## Release notes", "studio": "## Studio slides and research"}
failures = []


def check(ok, name):
    print(("PASS " if ok else "FAIL ") + name)
    if not ok:
        failures.append(name)


check(catalog.get("format") == 1, "catalog format 1")
ids = [e["id"] for e in entries]
check(len(ids) == len(set(ids)), f"catalog ids unique ({len(ids)} entries)")
keys = [(e["repo"], e["path"], e.get("lesson") or e.get("mode")) for e in entries]
check(len(keys) == len(set(keys)), "every example listed exactly once")

# The two sets of 24, from the catalog side and from the filesystem side.
for name, folder in (("standalone", "{track}/standalone/{lesson}.py"), ("museum", "{track}/{lesson}.py")):
    rows = [e for e in entries if e["set"] == name]
    wanted = {folder.format(track=t, lesson=l) for t in TRACKS for l in LESSONS}
    check(len(rows) == 24 == catalog["sets"][name]["count"], f"{name} set has 24 entries")
    check({e["path"] for e in rows} == wanted, f"{name} set covers six tracks times four lessons")
on_disk = {str(p.relative_to(examples)) for p in examples.glob("*/standalone/*.py")}
check(on_disk == {e["path"] for e in entries if e["set"] == "standalone"},
      "every standalone file on disk is in the catalog")
for language in ("go", "java"):
    lessons = sorted(e["lesson"] for e in entries if e["set"] == "observation" and e["track"] == language)
    check(lessons == sorted(LESSONS), f"{language} has four observation lessons")
starters = {e["path"] for e in entries if e["set"] == "starter"}
check({"python/quickstart.py", "tutorial.py"} <= starters, "SDK quickstart and tutorial listed")
streams = {e["path"] for e in entries if e["set"] == "streaming"}
check(streams == {"streaming/push.py", "streaming/push.mjs", "go/stream/main.go", "jvm/stream/StreamMuseum.java"},
      "streaming and the Go and Java stream variants listed")

# Per entry: path, rating, capability, links and quoted sources.
for e in entries:
    root = roots[e["repo"]]
    if not root.is_dir():
        print(f"SKIP {e['id']} path check (no {e['repo']} checkout)")
        continue
    problems = []
    if not (root / e["path"]).is_file():
        problems.append("path missing")
    if e["set"] in ("standalone", "museum"):
        rating = RATING[e["lesson"]]
    elif e["set"] in ("observation", "streaming"):
        rating = "Advanced"
    else:
        rating = "Beginner"
    if e["rating"] != rating:
        problems.append(f"rating should be {rating}")
    if not set(e["can"]) <= {"run", "observe", "replay"}:
        problems.append("unknown capability")
    if e["set"] == "observation" and "replay" in e["can"]:
        problems.append("Go and Java are observation only")
    if e["quickstart"] not in QUICKSTARTS:
        problems.append("unknown quickstart")
    if e["fixture"] not in catalog["fixtures"]:
        problems.append("unknown fixture")
    if e.get("lab") and not (tutorials / e["lab"]).is_file():
        problems.append("lab missing")
    source = root / e["source"]["path"]
    if not source.is_file() or e["source"]["quote"] not in source.read_text(encoding="utf-8"):
        problems.append(f"quote not found in {e['source']['path']}")
    url = ("../" if e["repo"] == "contextplay-tutorials" else catalog["repositories"][e["repo"]]["github"]) + e["path"]
    if f"]({url})" not in offline_files:
        problems.append("no link in gallery/offline-files.md")
    replay = e.get("replay")
    if replay:
        if not (root / replay["profile"]).is_file():
            problems.append("replay profile missing")
        if replay["source"] != "run" and replay["candidate"] not in (root / replay["source"]).read_text(encoding="utf-8"):
            problems.append(f"replay candidate not found in {replay['source']}")
    check(not problems, f"{e['id']} catalog row" + (": " + "; ".join(problems) if problems else ""))

# The fixture map names every story and states the same counts as the catalog.
counts = Counter(e["fixture"] for e in entries)
for fixture, heading in ANCHORS.items():
    row = next((line for line in fixtures_page.splitlines() if line.startswith(f"| [{heading[3:]}](")), "")
    ok = f"\n{heading}\n" in fixtures_page and row.rstrip().endswith(f"| {counts.get(fixture, 0)} |")
    check(ok, f"fixtures.md covers {fixture} with {counts.get(fixture, 0)} gallery entries")
check(set(ANCHORS) == set(catalog["fixtures"]), "six fixture stories")

with plan.open("w", encoding="utf-8") as out:
    for e in entries:
        replay = e.get("replay", {})
        fields = (e["id"], e["set"], e["verify"], e["repo"], e["path"], e["track"], e.get("lesson") or e.get("mode", ""),
                  e["expected"], e.get("also", ""), e.get("gap", ""), replay.get("candidate", ""))
        out.write("\x1f".join(fields) + "\n")
PY
"$sdk" -I "$work/catalog_check.py" "$tutorials" "$examples" "$core" "$work/entries.tsv" \
  >"$work/catalog.log" 2>&1 || echo "FAIL catalog checker exited early" >>"$work/catalog.log"
while IFS= read -r line; do
  case "$line" in
    "PASS "*) pass "${line#PASS }" ;;
    "SKIP "*) skip "${line#SKIP }" ;;
    "FAIL "*) fail "${line#FAIL }" ;;
    *) echo "    $line" ;;
  esac
done <"$work/catalog.log"
if [ ! -s "$work/entries.tsv" ]; then
  exit 1
fi

# 4. Run what gallery/offline-files.md shows: one standalone file from the examples root.
run_to "$work/run-now.log" "$work/examples" python3 -I python/standalone/team.py
expect "gallery Run one now: python3 -I python/standalone/team.py" "P-104 | DISPATCH TO Dock 7" "$work/run-now.log"

# 5. Helpers for framework environments, the planner, Go and Node.
# framework_python TRACK: set py to an interpreter with the SDK and the track's pinned packages.
# One cached interpreter per track in track_env_TRACK; macOS bash 3.2 has no associative arrays.
framework_python() {
  local track=$1 cache="track_env_$1"
  if [ "$track" = python ]; then
    py=$sdk
    return 0
  fi
  if [ -z "${!cache:-}" ]; then
    if sdk_env "$work/env-$track" -r "$examples/$track/standalone/requirements.txt" contextplay==0.1.0 \
      >"$work/env-$track.log" 2>&1; then
      printf -v "$cache" '%s' "$work/env-$track/bin/python"
    else
      printf -v "$cache" '%s' failed
    fi
  fi
  py=${!cache}
}

# The lines under "Set up" on gallery/offline-files.md, and the Plain Python variant below them.
observe_line() {
  local track=$1 name=$2 answer=$3 counts=$4
  shift 4
  framework_python "$track"
  if [ "$py" = failed ]; then
    fail "$name (could not install $track/standalone/requirements.txt, see $work/env-$track.log)"
    return 0
  fi
  run_to "$work/observe-$track.log" "$work/examples" "$py" scripts/observe.py "$@"
  expect "$name: answer" "$answer" "$work/observe-$track.log"
  expect "$name: counts" "$counts" "$work/observe-$track.log"
}
observe_line python "observe.py with python/standalone/observe.yaml" "FRAGILE | Glass Laboratory Jars" \
  "ContextPlay python · complete · " --config python/standalone/observe.yaml python python/standalone/chain.py
if [ "$frameworks" = 1 ]; then
  observe_line langgraph "observe.py langgraph" "Open the survey gate at 06:40." \
    "ContextPlay langgraph · complete · graph=1, model=2 · dropped=0 · run " langgraph langgraph/standalone/chain.py
else
  list "observe.py langgraph (set CONTEXTPLAY_VERIFY_FRAMEWORKS=1 to run)"
fi

planner=${CONTEXTPLAY_PLANNER_EXECUTABLE:-}
planner_ready() {
  if [ -n "$planner" ]; then
    return 0
  fi
  if command -v cargo >/dev/null 2>&1 &&
    cargo install -q --locked contextplay-plan --version 0.1.0 --root "$work/plan" >"$work/plan.log" 2>&1; then
    planner=$work/plan/bin/contextplay-plan
    return 0
  fi
  return 1
}

go_ready=0
if command -v go >/dev/null 2>&1 && [ -d "$core/sdk/go-client" ]; then
  cp -r "$core/sdk/go-client" "$work/go-client"
  go_ready=1
fi

node_ready=0
if command -v node >/dev/null 2>&1 && command -v npm >/dev/null 2>&1 && [ -f "$core/sdk/typescript/README.md" ]; then
  node_ready=1
fi

java_ready=0
# The macOS java stub prints no version.
java_major=$(java -version 2>&1 | sed -n 's/.*version "\([0-9]*\).*/\1/p' | head -n 1 || true)
if [ "${java_major:-0}" -ge 25 ] && javac -d "$work/java-client" \
  "$core/sdk/jvm-client/src/main/java/ai/contextplay/ObservationRecorder.java" >"$work/javac.log" 2>&1; then
  java_ready=1
fi

# 6. Run each catalog entry, or list why it is left to another check.
while IFS=$'\x1f' read -r -u 3 id set verify repo path track lesson expected also gap candidate; do
  dir=$work/run/$id
  mkdir -p "$dir"
  log=$work/run/$id.log
  case "$verify" in
    always | frameworks)
      if [ "$verify" = frameworks ] && [ "$frameworks" != 1 ]; then
        list "$id (set CONTEXTPLAY_VERIFY_FRAMEWORKS=1 to run)"
        continue
      fi
      framework_python "$track"
      if [ "$py" = failed ]; then
        fail "$id (could not install $track/standalone/requirements.txt, see $work/env-$track.log)"
        continue
      fi
      case "$set" in
        standalone)
          cp "$examples/$path" "$dir/"
          if [ "$track" = python ]; then
            run_to "$log" "$dir" python3 -I "$(basename "$path")"
          else
            run_to "$log" "$dir" "$py" -I "$(basename "$path")"
          fi
          expect "$id: $path" "$expected" "$log"
          ;;
        museum)
          cp "$examples/$path" "$dir/"
          run_to "$log" "$dir" "$py" -I "$(basename "$path")"
          expect "$id: $path" "$expected" "$log"
          ;;
        starter)
          if [ "$repo" = contextplay-tutorials ]; then
            cp "$tutorials/tutorial.py" "$tutorials/config.yaml" "$dir/"
            run_to "$log" "$dir" "$sdk" tutorial.py
            expect "$id: tutorial.py" "$expected" "$log"
            expect "$id: tutorial.py rejects a changed input" "$also" "$log"
            run_to "$log.2" "$dir" "$sdk" tutorial.py --workflow-first
            expect "$id: tutorial.py --workflow-first" "$expected" "$log.2"
            expect "$id: tutorial.py --workflow-first rejects a changed input" "$also" "$log.2"
          else
            cp "$examples/$path" "$dir/"
            run_to "$log" "$dir" "$sdk" -I "$(basename "$path")"
            expect "$id: $path" "$expected" "$log"
            expect "$id: $path rejects a changed input" "$also" "$log"
          fi
          ;;
        streaming)
          cp "$examples/streaming/push.py" "$examples/streaming/config.yaml" "$dir/"
          run_to "$log" "$dir" "$sdk" -I push.py complete
          expect "$id: push.py complete" "\"$expected\"" "$log"
          run_to "$log.gap" "$dir" "$sdk" -I push.py gap
          expect "$id: push.py gap" "\"$gap\"" "$log.gap"
          ;;
      esac
      # Chain replay in both scopes from the scratch examples copy (setup B+).
      if [ -n "$candidate" ]; then
        if [ "$frameworks" != 1 ]; then
          list "$id replay (set CONTEXTPLAY_VERIFY_FRAMEWORKS=1 to run)"
        elif ! planner_ready; then
          skip "$id replay (needs Rust and cargo for the planner)"
        else
          for scope in prompt workflow; do
            run_to "$log.$scope" "$work/examples" env CONTEXTPLAY_PLANNER_EXECUTABLE="$planner" \
              "$py" scripts/replay.py "$track" "$scope" --compare
            expect "$id replay $scope baseline" "\"result\": \"$expected\"" "$log.$scope"
            expect "$id replay $scope candidate" "\"result\": \"$candidate\"" "$log.$scope"
          done
        fi
      fi
      ;;
    go)
      if [ "$go_ready" != 1 ]; then
        skip "$id (needs Go 1.22+ and a core checkout)"
        continue
      fi
      if [ "$set" = streaming ]; then
        run_to "$log" "$work/go-client" env GOPROXY=off GOWORK=off go run "$examples/$path" "$lesson"
        expect "$id: go run $path $lesson" "\"status\":\"$expected\"" "$log"
      else
        run_to "$log" "$work/go-client" env GOPROXY=off GOWORK=off go run "$examples/$path" "$lesson"
        expect "$id: go run $path $lesson" "\"answer\":\"$expected\"" "$log"
      fi
      ;;
    node)
      if [ "$node_ready" != 1 ]; then
        skip "$id (needs Node.js 20+ with npm and a core checkout)"
        continue
      fi
      awk '/^```js/{inside=1; next} /^```/{if (inside) exit} inside' "$core/$path" >"$dir/experiment.mjs"
      if (cd "$dir" && npm init -y >/dev/null && npm install -q --no-audit --no-fund contextplay@0.1.0) \
        >"$work/node.log" 2>&1; then
        run_to "$log" "$dir" node experiment.mjs
        expect "$id: node experiment.mjs" "$expected" "$log"
      else
        fail "$id (npm install contextplay@0.1.0, see $work/node.log)"
      fi
      ;;
    java)
      if [ "$java_ready" != 1 ]; then
        skip "$id (needs JDK 25+ and a core checkout)"
        continue
      fi
      run_to "$log" "$work" java -cp "$work/java-client" "$examples/$path" "$lesson"
      if [ "$set" = streaming ]; then
        expect "$id: java $path $lesson" "\"status\":\"$expected\"" "$log"
      else
        expect "$id: java $path $lesson" "\"answer\":\"$expected\"" "$log"
      fi
      ;;
    none)
      list "$id (not verified here: needs the Node.js SDK built from a core checkout)"
      ;;
  esac
done 3<"$work/entries.tsv"

echo "wp5: $passes pass, $fails fail, $skips skip, $lists listed · scratch $work"
[ "$fails" -eq 0 ]
