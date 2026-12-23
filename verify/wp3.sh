#!/usr/bin/env bash
# Check the LangChain, Deep Agents, Google ADK and CrewAI quickstarts. verify/wp2.sh does the work
# and explains the options. WP3_TRACKS checks fewer pages, for example WP3_TRACKS=langchain.
set -euo pipefail

# WP3_TRACKS is a list of names, so it is split into words on purpose.
# shellcheck disable=SC2086
exec bash "$(dirname "${BASH_SOURCE[0]}")/wp2.sh" ${WP3_TRACKS:-langchain deepagents adk crewai}
