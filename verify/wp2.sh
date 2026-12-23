#!/usr/bin/env bash
# Check the quickstarts and plays 1 to 5 against the tested files in the examples repository.
#
# Usage: verify/wp2.sh [FRAMEWORK ...]
# Without names it checks python.md, langgraph.md and node.md. wp3.sh checks the other frameworks.
# The name playbook checks playbook/, for wp6.sh.
#
# Each page installs the pins of step-by-step/<framework>/requirements.txt and shows the file
# simple_prompt.py from that folder. This script installs those pins in a new environment, then
# runs the repository's check.py: it runs the file on Claude and OpenAI model names against a
# scripted stand-in on this machine, and compares the page's code and output with the result.
# For Node.js, check_node.mjs does the same with the packages of step-by-step/node/package.json.
# Installs use the network. No model provider is called, and your own keys are not passed on.
#
# The examples repository is cloned. Set CONTEXTPLAY_VERIFY_CLONE=0 to use the checkout in
# CONTEXTPLAY_EXAMPLES_DIR instead. Nothing is written inside a repository checkout.
set -euo pipefail

TUTORIALS="${CONTEXTPLAY_TUTORIALS_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
EXAMPLES="${CONTEXTPLAY_EXAMPLES_DIR:-$(dirname "$TUTORIALS")/contextplay-examples}"
WORK="${CONTEXTPLAY_VERIFY_DIR:-$(mktemp -d)}/quickstarts"
[ "$#" -gt 0 ] || set -- python langgraph node
failures=0

pass() { printf 'PASS %s\n' "$1"; }
fail() { printf 'FAIL %s\n' "$1"; failures=$((failures + 1)); }

if ! command -v uv >/dev/null 2>&1; then
  printf 'SKIP quickstarts (needs uv)\n'
  exit 0
fi

rm -rf "$WORK"
mkdir -p "$WORK/home"
if [ "${CONTEXTPLAY_VERIFY_CLONE:-1}" = 1 ]; then
  EXAMPLES="$WORK/contextplay-examples"
  if ! git clone -q --depth 1 https://github.com/contextplay-ai/contextplay-examples.git "$EXAMPLES"; then
    fail "git clone contextplay-examples"
    exit 1
  fi
fi
STEPS="$EXAMPLES/step-by-step"
if [ -f "$STEPS/check.py" ]; then
  pass "step-by-step files from $EXAMPLES"
else
  fail "no step-by-step/check.py in $EXAMPLES"
  exit 1
fi

# "If it does not match" quotes the error of a missing key first.
check_missing_key() {
  local quoted
  quoted="$(sed -n -e 's/^\*\*If it does not match\.\*\* `\([^`]*\)`.*/\1/p' \
    -e 's/^- \*\*`\([^`]*\)`\*\*: the key is not set.*/\1/p' "$page")"
  if [ -n "$quoted" ] && grep -qF -- "$quoted" "$WORK/$name-no-key.log"; then
    pass "$name.md: message of a missing key"
  else
    fail "$name.md: message of a missing key (log: $WORK/$name-no-key.log)"
  fi
}

check_node_page() {
  local app="$WORK/node" pins
  if ! command -v npm >/dev/null 2>&1; then
    printf 'SKIP node.md (needs Node.js 20.11 or later and npm)\n'
    return 0
  fi
  pins="$(node -p 'Object.entries(require(process.argv[1]).dependencies).map((pin) => pin.join("@")).sort().join("\n")' "$STEPS/node/package.json")"
  if [ "$(sed -n 's/^npm install //p' "$page" | tr ' ' '\n' | sort)" = "$pins" ]; then
    pass "node.md installs the pins of step-by-step/node/package.json"
  else
    fail "node.md installs the pins of step-by-step/node/package.json"
  fi
  mkdir -p "$app"
  cp "$STEPS"/node/*.mjs "$STEPS/node/package.json" "$app/"
  if npm install --prefix "$app" --no-audit --no-fund >"$WORK/node-install.log" 2>&1; then
    pass "node: install"
  else
    fail "node: install (log: $WORK/node-install.log)"
    return 0
  fi
  if env -i PATH="$PATH" HOME="$HOME" NODE_PATH="$app/node_modules" node "$STEPS/check_node.mjs" simple-prompt \
    --quickstarts "$TUTORIALS/quickstarts" >"$WORK/node.log" 2>&1; then
    pass "node.md: code and output"
  else
    fail "node.md: code and output (log: $WORK/node.log)"
    tail -n 5 "$WORK/node.log" | sed 's/^/    /'
  fi
  # Nothing listens on port 9.
  (cd "$app" && env -i PATH="$PATH" HOME="$WORK/home" ANTHROPIC_BASE_URL=http://127.0.0.1:9 \
    node simple-prompt.mjs) >"$WORK/node-no-key.log" 2>&1 || true
  check_missing_key
}

for name in "$@"; do
  page="$TUTORIALS/quickstarts/$name.md"
  if [ "$name" = node ]; then
    check_node_page
    continue
  fi
  first=simple_prompt
  pages=(simple_prompt --quickstarts "$TUTORIALS/quickstarts")
  if [ "$name" = playbook ]; then
    page="$TUTORIALS/playbook/README.md"
    first=find_the_call
    pages=(--playbook "$TUTORIALS/playbook")
  fi
  pins="$STEPS/$name/requirements.txt"
  python="$WORK/.venv-$name/bin/python"
  if [ ! -f "$page" ] || [ ! -f "$pins" ]; then
    fail "$name: no page $page, or no $pins"
    continue
  fi

  # 1. Set up. The page names exactly the pins that are installed here.
  if [ "$(sed -n '/pip install/,/^export/p' "$page" | tr -d '"' | tr ' ' '\n' | grep '==' | sort)" = "$(grep '==' "$pins" | sort)" ]; then
    pass "$name.md installs the pins of step-by-step/$name/requirements.txt"
  else
    fail "$name.md installs the pins of step-by-step/$name/requirements.txt"
  fi
  if uv venv -q --python 3.13 "$WORK/.venv-$name" >"$WORK/$name-install.log" 2>&1 &&
    uv pip install -q --python "$python" -r "$pins" >>"$WORK/$name-install.log" 2>&1; then
    pass "$name: install"
  else
    fail "$name: install (log: $WORK/$name-install.log)"
    continue
  fi

  # 2 and 3. The page's code is the tested file, and its output is what the file prints.
  if env -i PATH="$PATH" HOME="$HOME" "$python" "$STEPS/check.py" "$name" "${pages[@]}" >"$WORK/$name.log" 2>&1; then
    pass "$name.md: code and output"
  else
    fail "$name.md: code and output (log: $WORK/$name.log)"
    tail -n 5 "$WORK/$name.log" | sed 's/^/    /'
  fi

  # Nothing listens on port 9. The other settings come from check.py: they stop the frameworks
  # from sending usage data.
  env -i PATH="$PATH" HOME="$WORK/home" ANTHROPIC_BASE_URL=http://127.0.0.1:9 \
    CREWAI_DISABLE_TELEMETRY=true CREWAI_TRACING_ENABLED=false OTEL_SDK_DISABLED=true LANGSMITH_TRACING=false \
    "$python" "$STEPS/$name/$first.py" >"$WORK/$name-no-key.log" 2>&1 || true
  if [ "$name" = playbook ]; then page="$TUTORIALS/playbook/01-find-the-call.md"; fi
  check_missing_key
done

if [ "$failures" -gt 0 ]; then
  printf 'quickstarts: %s failure(s)\n' "$failures"
  exit 1
fi
printf 'quickstarts: all checks passed\n'
