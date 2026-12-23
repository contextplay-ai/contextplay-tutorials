#!/usr/bin/env bash
# Verify the offline Node.js starter and the Go and Java quickstarts (WP4). wp2.sh checks node.md.
# Installs use the network, and so do the clones of core and the examples repository. Set
# CONTEXTPLAY_CORE_DIR to use a core checkout instead, and CONTEXTPLAY_VERIFY_CLONE=0 to use the
# examples checkout in CONTEXTPLAY_EXAMPLES_DIR. No model provider is called.
set -euo pipefail

TUTORIALS_DIR="${CONTEXTPLAY_TUTORIALS_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
CORE_DIR="${CONTEXTPLAY_CORE_DIR:-}"
EXAMPLES_DIR="${CONTEXTPLAY_EXAMPLES_DIR:-$(dirname "$TUTORIALS_DIR")/contextplay-examples}"
[ "${CONTEXTPLAY_VERIFY_CLONE:-1}" = 0 ] || EXAMPLES_DIR=""
WORK="${CONTEXTPLAY_VERIFY_DIR:-$(mktemp -d)}/wp4"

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

  # What the handbook says about both scopes, and the messages of the Node.js SDK.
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

# ---------------------------------------------------------------- Go and Java
# Each page shows a file of step-by-step/other-languages in the examples repository. The commands
# below come from the page. A scripted stand-in from that repository answers in place of Claude.
STEPS="$WORK/contextplay-examples/step-by-step"

# repo NAME DIR: link a checkout, or clone the public repository when DIR is empty.
repo() {
  if [ -n "$2" ]; then
    ln -s "$2" "$WORK/$1"
  else
    git clone --quiet --depth 1 "https://github.com/contextplay-ai/$1.git" "$WORK/$1"
  fi
}
# block PAGE LANGUAGE N: the Nth fenced block of that language.
block() {
  awk -v open="\`\`\`$2" -v want="$3" '$0 == open {n++; on = (n == want); next} /^```/ {on = 0} on' "$1"
}
# IDs and times differ in every run.
mask() {
  sed -E -e 's/"(id|run_id|invocation_id)": ?"[^"]*"/"\1"/' -e 's/"duration_ms": ?[0-9]+/"duration_ms"/'
}

check_language() {
  local name="$1" file="$2" page="$TUTORIALS_DIR/quickstarts/$1.md" app="$WORK/museum-$1"
  if block "$page" "$name" 1 | cmp -s - "$STEPS/other-languages/$name/$file"; then
    pass "$name.md: shows the tested $file"
  else
    fail "$name.md: shows the tested $file"
  fi
  block "$page" sh 1 | grep -v -e '^git clone' -e '^export' >"$WORK/$name-setup.sh"
  if (cd "$WORK" && bash -e "$name-setup.sh") >"$WORK/$name-setup.log" 2>&1; then
    pass "$name.md: set up"
  else
    fail "$name.md: set up (log: $WORK/$name-setup.log)"
    return 0
  fi
  block "$page" "$name" 1 >"$app/$file"
  block "$page" sh 2 >"$WORK/$name-run.sh"
  (cd "$app" && ANTHROPIC_API_KEY=offline ANTHROPIC_BASE_URL="$url" bash "$WORK/$name-run.sh") >"$WORK/$name.out" 2>&1 || true
  if [ "$(mask <"$WORK/$name.out")" = "$(block "$page" text 1 | mask)" ]; then
    pass "$name.md: output"
  else
    fail "$name.md: output (log: $WORK/$name.out)"
  fi
  # Nothing listens on port 9. Another HOME hides a sign-in that Anthropic's SDK would use.
  (cd "$app" && env -u ANTHROPIC_API_KEY -u ANTHROPIC_AUTH_TOKEN HOME="$WORK" ANTHROPIC_BASE_URL=http://127.0.0.1:9 \
    bash "$WORK/$name-run.sh") >"$WORK/$name-no-key.out" 2>&1 || true
  expect "$name.md: message of a missing key" "$WORK/$name-no-key.out" \
    "$(sed -n 's/^\*\*If it does not match\.\*\* `\([^`]*\)`.*/\1/p' "$page")"
}

# The macOS java stub prints no version.
go_minor="$(go env GOVERSION 2>/dev/null | sed -n 's/^go1\.\([0-9]*\).*/\1/p' || true)"
java_major="$(java -version 2>&1 | sed -n 's/.*version "\([0-9]*\).*/\1/p' | head -n 1 || true)"
if [ "${go_minor:-0}" -ge 25 ] || [ "${java_major:-0}" -ge 25 ]; then
  repo contextplay "$CORE_DIR"
  repo contextplay-examples "$EXAMPLES_DIR"
  python3 "$STEPS/standin.py" 0 "$WORK/requests.jsonl" >"$WORK/url" &
  trap 'kill %1' EXIT
  for _ in $(seq 50); do [ -s "$WORK/url" ] && break || sleep 0.1; done
  url="$(cat "$WORK/url")"
fi
if [ "${go_minor:-0}" -ge 25 ]; then
  GOPATH="$(go env GOPATH)" GOCACHE="$(go env GOCACHE)"
  export GOPATH GOCACHE
  check_language go main.go
else
  skip "go.md (needs Go 1.25 or later)"
fi
if [ "${java_major:-0}" -ge 25 ]; then
  check_language java Museum.java
else
  skip "java.md (needs JDK 25 or later)"
fi

if [ "$fails" -ne 0 ]; then
  printf 'wp4: %d FAIL\n' "$fails"
  exit 1
fi
printf 'wp4: done\n'
