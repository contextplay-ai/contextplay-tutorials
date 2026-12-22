#!/usr/bin/env bash
# Check the beginner program: style, links, then every verify/wpN.sh.
#
# Usage: scripts/check-beginner.sh [--static | --fast | --full] [--offline] [wpN ...]
#
#   --static  Style and link checks, bash -n on every verify script, compile checks
#             for the starter files. No installs, no network. About two seconds.
#   --fast    Default. --static, then every verify script with the settings below.
#             Installs use the network unless --offline is given.
#               CONTEXTPLAY_VERIFY_CLONE=0         wp3 and wp6 copy the local examples
#                                                  checkout instead of cloning it
#               WP3_TRACKS=langchain               wp3 runs one representative track
#               CONTEXTPLAY_VERIFY_FRAMEWORKS=0    wp5 runs only entries without a framework
#               CONTEXTPLAY_CORE_DIR=<scratch>     a core copy with the local examples mounted
#                                                  at examples/, built once for wp4, wp5, wp7
#               CONTEXTPLAY_PLANNER_EXECUTABLE     contextplay-plan installed once and reused
#                                                  by wp1, wp2 and wp6 (wp3 installs its own,
#                                                  as its pages do)
#   --full    --static, then every verify script with its own defaults: wp3 and wp6 clone the
#             examples repository, wp3 runs all four tracks, wp5 runs framework entries, and
#             wp6 installs the planner unless CONTEXTPLAY_PLANNER_EXECUTABLE is set.
#   --offline Use only warm package caches (UV_OFFLINE, CARGO_NET_OFFLINE, npm offline).
#             wp1 installs with pip from PyPI; set PIP_FIND_LINKS to a folder holding the
#             contextplay 0.1.0 wheel and its dependencies to run it offline too.
#   wpN ...   Run only these verify scripts (for example: wp1 wp5).
#
# Each verify script gets its own scratch folder under CONTEXTPLAY_VERIFY_DIR (default: a new
# temporary folder). Nothing is written inside a repository checkout. Checkouts are found with
# CONTEXTPLAY_TUTORIALS_DIR, CONTEXTPLAY_EXAMPLES_DIR and CONTEXTPLAY_CORE_DIR, as in AUTHORING.md.
# Exit status is non-zero when any check fails.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
mode=fast
offline=0
only=()
for arg in "$@"; do
  case "$arg" in
    --static | --fast | --full) mode="${arg#--}" ;;
    --offline) offline=1 ;;
    wp[0-9]*) only+=("$arg") ;;
    -h | --help) sed -n '2,/^set -euo/p' "$0" | sed '$d; s/^# \{0,1\}//'; exit 0 ;;
    *) echo "unknown argument: $arg" >&2; exit 2 ;;
  esac
done

export CONTEXTPLAY_TUTORIALS_DIR="${CONTEXTPLAY_TUTORIALS_DIR:-$root}"
export CONTEXTPLAY_EXAMPLES_DIR="${CONTEXTPLAY_EXAMPLES_DIR:-$(dirname "$root")/contextplay-examples}"
scratch="${CONTEXTPLAY_VERIFY_DIR:-$(mktemp -d)}"
mkdir -p "$scratch"
scratch="$(cd "$scratch" && pwd)"

rows=()
failed=0
row() { rows+=("$(printf '%-14s %-6s %s' "$1" "$2" "$3")"); [ "$2" = FAIL ] && failed=1 || true; }

# ------------------------------------------------------------------ static checks
step() {
  local name="$1"
  shift
  if "$@" >"$scratch/$name.log" 2>&1; then
    row "$name" PASS "$(tail -n 1 "$scratch/$name.log")"
    # A passing check can still say what it could not check.
    grep '^WARN' "$scratch/$name.log" | sed 's/^/  /' || true
  else
    row "$name" FAIL "see $scratch/$name.log"
    if grep -q '^FAIL' "$scratch/$name.log"; then
      grep '^FAIL' "$scratch/$name.log" | head -n 20 | sed 's/^/  /'
    else
      tail -n 5 "$scratch/$name.log" | sed 's/^/  /'
    fi
  fi
}

echo "== static checks"
step check_style python3 "$root/scripts/check_style.py"
step check_links python3 "$root/scripts/check_links.py"
step links-test python3 -B "$root/scripts/test_check_links.py"
step verify-syntax bash -c 'for f in "$1"/verify/wp*.sh; do bash -n "$f" || exit 1; done; echo "bash -n ok"' _ "$root"
step py-compile python3 -c 'import sys; [compile(open(f, encoding="utf-8").read(), f, "exec") for f in sys.argv[1:]]; print("compiled", len(sys.argv) - 1, "files")' \
  "$root/start/first_replay.py" "$root/start/first_report.py" "$root/scripts/check_links.py" "$root/scripts/check_style.py" "$root/tutorial.py"
if command -v node >/dev/null 2>&1; then
  step node-check bash -c 'node --check "$1" && echo "node --check ok"' _ "$root/quickstarts/starters/experiment.mjs"
else
  row node-check SKIP "node not installed"
fi

# ------------------------------------------------------------------ verify scripts
if [ "$mode" != static ]; then
  if [ "$offline" = 1 ]; then
    export UV_OFFLINE=1 CARGO_NET_OFFLINE=true npm_config_offline=true
    [ -n "${PIP_FIND_LINKS:-}" ] && export PIP_NO_INDEX=1
  fi
  if [ "$mode" = fast ]; then
    export CONTEXTPLAY_VERIFY_CLONE=0 WP3_TRACKS="${WP3_TRACKS:-langchain}" CONTEXTPLAY_VERIFY_FRAMEWORKS=0
    if [ -z "${CONTEXTPLAY_CORE_DIR:-}" ] && [ -d "$(dirname "$root")/contextplay" ]; then
      # Core with the examples mounted, copied once (the recipe in AUTHORING.md).
      cp -r "$(dirname "$root")/contextplay" "$scratch/core"
      rm -rf "$scratch/core/examples" "$scratch/core/.venv" "$scratch/core/target"
      cp -r "$CONTEXTPLAY_EXAMPLES_DIR" "$scratch/core/examples"
      export CONTEXTPLAY_CORE_DIR="$scratch/core"
    fi
    if [ -z "${CONTEXTPLAY_PLANNER_EXECUTABLE:-}" ] && command -v cargo >/dev/null 2>&1; then
      if cargo install -q --locked contextplay-plan --version 0.1.0 --root "$scratch/plan" >"$scratch/planner.log" 2>&1; then
        export CONTEXTPLAY_PLANNER_EXECUTABLE="$scratch/plan/bin/contextplay-plan"
      fi
    fi
  else
    export WP3_TRACKS="${WP3_TRACKS:-langchain deepagents adk crewai}" CONTEXTPLAY_VERIFY_FRAMEWORKS=1
  fi

  for script in "$root"/verify/wp*.sh; do
    name="$(basename "$script" .sh)"
    if [ "${#only[@]}" -gt 0 ] && [[ " ${only[*]} " != *" $name "* ]]; then continue; fi
    echo "== $name ($mode)"
    log="$scratch/$name.log"
    start=$SECONDS
    status=0
    CONTEXTPLAY_VERIFY_DIR="$scratch/$name" bash "$script" >"$log" 2>&1 </dev/null || status=$?
    took=$((SECONDS - start))
    p=$(grep -c '^PASS' "$log" || true)
    f=$(grep -c '^FAIL' "$log" || true)
    s=$(grep -c '^SKIP' "$log" || true)
    grep -E '^(FAIL|SKIP)' "$log" | sed 's/^/  /' || true
    summary="$p pass, $f fail, $s skip, ${took}s"
    if [ "$status" -ne 0 ] || [ "$f" -ne 0 ]; then
      row "$name" FAIL "$summary, exit $status, log $log"
    elif [ "$p" -eq 0 ] && [ "$s" -gt 0 ]; then
      row "$name" SKIP "$summary"
    else
      row "$name" PASS "$summary"
    fi
  done
fi

echo
echo "== summary ($mode mode, logs in $scratch)"
printf '%s\n' "${rows[@]}"
exit "$failed"
