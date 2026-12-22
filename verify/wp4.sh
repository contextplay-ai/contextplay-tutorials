#!/usr/bin/env bash
# Verify the Node.js, Go and Java quickstarts (WP4).
# Runs each documented command in page order and checks its output with grep -F.
# Network is used only for npm install and, when no populated core is given, git clone.
set -euo pipefail

TUTORIALS_DIR="${CONTEXTPLAY_TUTORIALS_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
CORE_DIR="${CONTEXTPLAY_CORE_DIR:-}"
WORK="${CONTEXTPLAY_VERIFY_DIR:-$(mktemp -d)}/wp4"
CORE_URL="https://github.com/contextplay-ai/contextplay.git"
ANSWER='"answer":"Today: Orbit opens at 10:30 in Hall B."'

rm -rf "$WORK"
mkdir -p "$WORK"
fails=0
pass() { printf 'PASS %s\n' "$1"; }
fail() { printf 'FAIL %s\n' "$1"; fails=$((fails + 1)); }
skip() { printf 'SKIP %s\n' "$1"; }

# expect NAME FILE STRING...: every STRING must appear in FILE.
expect() {
  local name="$1" file="$2"
  shift 2
  local text
  for text in "$@"; do
    if ! grep -qF -- "$text" "$file"; then
      fail "$name (missing: $text)"
      return 0
    fi
  done
  pass "$name"
}

# ---------------------------------------------------------------- Node.js
node_major() { node -p 'process.versions.node.split(".")[0]' 2>/dev/null || echo 0; }

if ! command -v node >/dev/null || ! command -v npm >/dev/null; then
  skip "node (needs Node.js 20+ and npm)"
elif [ "$(node_major)" -lt 20 ]; then
  skip "node (needs Node.js 20+, found $(node --version))"
else
  ln -s "$TUTORIALS_DIR" "$WORK/contextplay-tutorials"
  mkdir "$WORK/contextplay-node"
  cd "$WORK/contextplay-node"
  if npm install --no-audit --no-fund contextplay@0.1.0 >"$WORK/npm.log" 2>&1; then
    pass "node: npm install contextplay@0.1.0"
  else
    fail "node: npm install contextplay@0.1.0"
  fi
  if cp ../contextplay-tutorials/quickstarts/starters/experiment.mjs .; then
    pass "node: cp starter"
  else
    fail "node: cp starter"
  fi
  node experiment.mjs >"$WORK/node.out" 2>&1 || true
  expect "node: node experiment.mjs" "$WORK/node.out" \
    "Open at 06:40 → Close at 06:40" "[ 'writer' ]" "[ 'extract', 'writer' ]" "same writer request: true"
  if [ "$(grep -cF 'Open at 06:40 → Close at 06:40' "$WORK/node.out")" = 2 ]; then
    pass "node: baseline and candidate in both scopes"
  else
    fail "node: baseline and candidate in both scopes"
  fi

  # Claims made in "What you just saw" and "Add this to your own app".
  cat >"$WORK/contextplay-node/claims.mjs" <<'EOF'
import { Experiment, digest } from "contextplay";
const release = { extract: { prefix: "" }, writer: { prefix: "Open at " } };
const experiment = new Experiment(
  release,
  (step, recipe, input) => ({ prefix: recipe.prefix, input }),
  (step, request) => request.prefix + request.input,
  (entry, invoke) => invoke("writer", invoke("extract", entry)),
);
const edit = { step: "writer", field: "prefix", value: "Close at " };
const single = experiment.run("prompt", edit, { snapshot: { step: "writer", inputs: "06:40" }, compare: true });
const full = experiment.run("workflow", edit, { entry: "06:40", compare: true });
const writer = full.candidate.calls.find(call => call.step === "writer");
console.log("same writer request:", digest(single.candidate.calls[0].request) === digest(writer.request));
console.log("revisions differ:", single.baseline.revision !== single.candidate.revision);
console.log("workflow baseline:", full.baseline.result);
console.log("workflow result:", full.candidate.result);
const asyncInfer = new Experiment(release, (step, recipe, input) => ({ prefix: recipe.prefix, input }),
  async (step, request) => request.prefix + request.input, (entry, invoke) => invoke("writer", entry));
for (const [label, run] of [
  ["async", () => asyncInfer.run("prompt", edit, { snapshot: { step: "writer", inputs: "06:40" } })],
  ["typo", () => experiment.run("prompt", { step: "writer", field: "prefx", value: "x" }, { snapshot: { step: "writer", inputs: "06:40" } })],
  ["no snapshot", () => experiment.run("prompt", edit, {})],
]) {
  try { run(); } catch (error) { console.log(label + ":", error.message); }
}
EOF
  node claims.mjs >"$WORK/claims.out" 2>&1 || true
  expect "node: digest and arm claims" "$WORK/claims.out" \
    "same writer request: true" "revisions differ: true" "workflow baseline: Open at 06:40" \
    "workflow result: Close at 06:40"
  expect "node: failure messages" "$WORK/claims.out" \
    "typo: unknown step or field" "no snapshot: prompt invocation inputs required" \
    "async: infer must be a synchronous callback"

  mkdir "$WORK/elsewhere"
  cp experiment.mjs "$WORK/elsewhere/"
  (cd "$WORK/elsewhere" && node experiment.mjs) >"$WORK/node-missing.out" 2>&1 || true
  expect "node: missing package message" "$WORK/node-missing.out" \
    "Error [ERR_MODULE_NOT_FOUND]: Cannot find package 'contextplay'"
fi

# ---------------------------------------------------------------- core checkout for Go and Java
core_ready=0
prepare_core() {
  if [ "$core_ready" = 1 ]; then return 0; fi
  cd "$WORK"
  if [ -n "$CORE_DIR" ] && [ -f "$CORE_DIR/examples/go/main.go" ]; then
    cp -r "$CORE_DIR" "$WORK/contextplay"
    pass "core: copy of $CORE_DIR (stands in for git clone --recurse-submodules)"
  elif git clone --quiet --recurse-submodules "$CORE_URL" >"$WORK/clone.log" 2>&1; then
    pass "core: git clone --recurse-submodules"
  else
    fail "core: git clone --recurse-submodules"
    return 1
  fi
  core_ready=1
}

# ---------------------------------------------------------------- Go
if ! command -v go >/dev/null; then
  skip "go (needs Go 1.22+)"
elif prepare_core; then
  cd "$WORK/contextplay/sdk/go-client"
  # Step 1 runs team; the other lessons feed "What you just saw".
  for lesson in team prompt chain tools; do
    GOPROXY=off GOWORK=off go run ../../examples/go/main.go "$lesson" >"$WORK/go-$lesson.out" 2>&1 || true
  done
  count() { grep -oF '"framework":"go"' "$1" | wc -l | tr -d ' '; }
  expect "go: prompt" "$WORK/go-prompt.out" '"lesson":"prompt"' "$ANSWER" '"catalog_reads":0,"messages_staged":0'
  expect "go: chain" "$WORK/go-chain.out" '"lesson":"chain"' "$ANSWER" '"catalog_reads":0,"messages_staged":0'
  expect "go: tools" "$WORK/go-tools.out" '"lesson":"tools"' "$ANSWER" '"catalog_reads":1,"messages_staged":0'
  expect "go: team" "$WORK/go-team.out" '"lesson":"team"' "$ANSWER" '"catalog_reads":1,"messages_staged":1' \
    '"boundary":"client_request"' '"fidelity":"metadata"'
  got="$(count "$WORK/go-prompt.out") $(count "$WORK/go-chain.out") $(count "$WORK/go-tools.out") $(count "$WORK/go-team.out")"
  if [ "$got" = "2 4 3 7" ]; then pass "go: event counts 2 4 3 7"; else fail "go: event counts (got $got)"; fi
  order="$(grep -oE '"kind":"[a-z]+"|"path":\[[^]]*\]' "$WORK/go-team.out" | tr '\n' ' ')"
  want='"kind":"tool" "path":["researcher","catalog"] "kind":"provider" "path":["researcher","research"] "kind":"model" "path":["researcher","research"] "kind":"agent" "path":["researcher"] "kind":"provider" "path":["guide","answer"] "kind":"model" "path":["guide","answer"] "kind":"agent" "path":["guide"] '
  if [ "$order" = "$want" ]; then pass "go: team event order"; else fail "go: team event order (got $order)"; fi

  # Failure rows in "If something went wrong".
  (cd "$WORK/contextplay" && GOPROXY=off GOWORK=off go run examples/go/main.go prompt) >"$WORK/go-root.out" 2>&1 || true
  expect "go: examples path from repository root" "$WORK/go-root.out" "go.mod file not found in current directory or any parent directory"
  (cd "$WORK/contextplay" && GOPROXY=off GOWORK=off go run ../../examples/go/main.go team) >"$WORK/go-root-page.out" 2>&1 || true
  expect "go: page command from repository root" "$WORK/go-root-page.out" "stat ../../examples/go/main.go: no such file or directory"
  GOPROXY=off GOWORK=off go run ../../examples/go/main.go museum >"$WORK/go-name.out" 2>&1 || true
  expect "go: misspelled lesson" "$WORK/go-name.out" "choose prompt, chain, tools, or team"
  mkdir -p "$WORK/nosub/sdk" "$WORK/nosub/examples"
  cp -r "$WORK/contextplay/sdk/go-client" "$WORK/nosub/sdk/"
  (cd "$WORK/nosub/sdk/go-client" && GOPROXY=off GOWORK=off go run ../../examples/go/main.go prompt) >"$WORK/go-nosub.out" 2>&1 || true
  expect "go: clone without submodules" "$WORK/go-nosub.out" "stat ../../examples/go/main.go: no such file or directory"
fi

# ---------------------------------------------------------------- Java
java_major() {
  java -version 2>&1 | sed -n 's/.*version "\([0-9][0-9]*\).*/\1/p' | head -n 1
}
# macOS ships java and javac stubs that exit non-zero without a JDK.
if ! command -v java >/dev/null || ! command -v javac >/dev/null || ! java -version >/dev/null 2>&1; then
  skip "java (needs JDK 25)"
else
  major="$(java_major)"
  major="${major:-0}"
  if [ "$major" -ge 25 ] && command -v uv >/dev/null && command -v gofmt >/dev/null && prepare_core; then
    cd "$WORK/contextplay"
    if uv sync --locked --python 3.13 >"$WORK/uv.log" 2>&1; then pass "java: uv sync --locked"; else fail "java: uv sync --locked"; fi
    if .venv/bin/python scripts/package-clients.py --output tmp/client-demo >"$WORK/jar.log" 2>&1; then
      pass "java: package-clients.py"
    else
      fail "java: package-clients.py"
    fi
    java -cp tmp/client-demo/contextplay-jvm.jar examples/jvm/Museum.java prompt >"$WORK/java-prompt.out" 2>&1 || true
    expect "java: prompt" "$WORK/java-prompt.out" '"lesson":"prompt"' "$ANSWER" '"catalog_reads":0,"messages_staged":0'
    java -cp tmp/client-demo/contextplay-jvm.jar examples/jvm/Museum.java team >"$WORK/java-team.out" 2>&1 || true
    expect "java: team" "$WORK/java-team.out" '"lesson":"team"' "$ANSWER" '"catalog_reads":1,"messages_staged":1'
  else
    skip "java (needs JDK 25, uv and gofmt; found JDK $major)"
  fi
  if [ "$major" -lt 25 ]; then
    # The page quotes these two messages, reproduced on an older JDK.
    printf 'final class Probe {}\n' >"$WORK/Probe.java"
    javac --release 25 -d "$WORK/probe" "$WORK/Probe.java" >"$WORK/javac.out" 2>&1 || true
    expect "java: old JDK message" "$WORK/javac.out" "error: release version 25 not supported"
    (cd "$WORK" && java -cp nothing.jar examples/jvm/Museum.java team) >"$WORK/java-missing.out" 2>&1 || true
    expect "java: missing example message" "$WORK/java-missing.out" "Could not find or load main class examples.jvm.Museum.java"
  fi
fi

if [ "$fails" -ne 0 ]; then
  printf 'wp4: %d FAIL\n' "$fails"
  exit 1
fi
printf 'wp4: done\n'
