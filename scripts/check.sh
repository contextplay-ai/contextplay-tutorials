#!/usr/bin/env bash
# Assumes the pinned core and its locked development environment are installed.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
core="${CONTEXTPLAY_CORE_DIR:-$root/core}"
core="$(cd "$core" && pwd)"
python="$core/.venv/bin/python"
"$python" "$root/tutorial.py"
"$python" "$root/tutorial.py" --workflow-first
cd "$core"
"$python" -m examples.check python langgraph
