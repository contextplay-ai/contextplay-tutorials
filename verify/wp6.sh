#!/usr/bin/env bash
# Check playbook/. Plays 1 to 5: wp2.sh runs the tested files behind the pages against a scripted
# stand-in and compares code and output. Play 6: this script runs its commands when a contextplay
# binary is on PATH. It has no browser session, so it takes the titles from the command line.
#
# The settings of wp2.sh apply. Nothing is written inside a checkout.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export CONTEXTPLAY_VERIFY_DIR="${CONTEXTPLAY_VERIFY_DIR:-$(mktemp -d)}"
work="$CONTEXTPLAY_VERIFY_DIR/studio"
failures=0

pass() { printf 'PASS %s\n' "$1"; }
fail() { printf 'FAIL %s\n' "$1"; failures=$((failures + 1)); }
# expect NAME FILE TEXT: TEXT must appear in FILE.
expect() { if grep -qF -- "$3" "$2"; then pass "$1"; else fail "$1 (missing: $3, see $2)"; fi; }

bash "$here/wp2.sh" playbook || failures=1

if ! command -v contextplay >/dev/null 2>&1; then
  printf 'SKIP play 6 (needs contextplay 0.1.0: cargo install --locked contextplay --version 0.1.0)\n'
else
  rm -rf "$work"
  mkdir -p "$work/contextplay-demo"
  cd "$work/contextplay-demo"
  unset CONTEXTPLAY_URL CONTEXTPLAY_CONFIG CONTEXTPLAY_TOKEN
  contextplay --version >../version.txt 2>&1 || true
  expect "play 6: version" ../version.txt "contextplay 0.1.0"
  contextplay init >../init.txt 2>&1 || true
  expect "play 6: init" ../init.txt '"status":"initialized"'
  python3 -m venv .venv
  if .venv/bin/python -m pip install -q 'contextplay[worker]==0.1.0' >../pip.txt 2>&1; then
    pass "play 6: worker install"
  else
    fail "play 6: worker install (see $work/pip.txt)"
  fi
  contextplay replay --compare >../prompt.json 2>../prompt.err || true
  contextplay replay --mode workflow --compare >../workflow.json 2>../workflow.err || true
  .venv/bin/python - ../prompt.json ../workflow.json >../titles.txt 2>&1 <<'PY' || true
import json, sys
prompt, workflow = (json.load(open(path)) for path in sys.argv[1:])
print(prompt["plan"]["inferences"], *(len(prompt[arm]["result"]) for arm in ("baseline", "candidate")))
print(*(workflow[arm]["result"]["layout"] for arm in ("baseline", "candidate")), sep=" | ")
PY
  expect "play 6: at most 2 model calls, titles of 60 and 32 characters" ../titles.txt "2 60 32"
  expect "play 6: wrap and single line" ../titles.txt "wrap | single line"
  contextplay serve >../serve.txt 2>&1 &
  server=$!
  for _ in $(seq 1 30); do
    if grep -q 'ContextPlay at' ../serve.txt || ! kill -0 "$server" 2>/dev/null; then break; fi
    sleep 1
  done
  expect "play 6: serve" ../serve.txt "ContextPlay at http://127.0.0.1:8417"
  if curl -fs http://127.0.0.1:8417/slides.html >../slides.html; then pass "play 6: slides.html"; else fail "play 6: slides.html"; fi
  kill "$server" 2>/dev/null || true
  wait "$server" 2>/dev/null || true
fi

if [ "$failures" -gt 0 ]; then
  printf 'playbook: failures. Logs in %s\n' "$CONTEXTPLAY_VERIFY_DIR"
  exit 1
fi
printf 'playbook: all checks passed\n'
