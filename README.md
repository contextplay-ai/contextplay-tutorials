<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="brand/lockup-reverse.svg">
    <img src="brand/lockup.svg" width="248" alt="ContextPlay">
  </picture>
</p>

# ContextPlay tutorials

**Change the context. Keep the code.** Start with one writer, then trace how a tool result reaches it. Compare both answers before deciding which instruction to keep.

[Core](https://github.com/contextplay-ai/contextplay) · [Documentation](https://contextplay-ai.github.io/contextplay/docs/) · [Examples](https://github.com/contextplay-ai/contextplay-examples)

The first lesson uses a synthetic museum catalog and an offline provider. Run it without a server or API key, then trace the same edit through the framework you use.

## New to ContextPlay?

Start with [lesson 1 in your browser](https://contextplay-ai.github.io/contextplay/docs/). You change one instruction and read both answers, with nothing to install. Then follow the beginner program in order. The first replay needs Git to clone this repository, Python 3.11 or newer and one package from PyPI. No Rust, uv, core clone, server or model key. In about 10 minutes you see the baseline and candidate answers for one edit, in prompt scope and in workflow scope.

| Section | What you will do |
| --- | --- |
| [Start here](start/README.md) | Check your install, run a first replay and read the report |
| [Quickstarts](quickstarts/README.md) | Run one example in your framework, then edit one call. Plain Python, LangGraph, LangChain, Deep Agents, Google ADK, CrewAI and Node.js replay the edit. Go and Java observe only. Java builds its client from a core checkout and needs JDK 25, uv, Python 3.13 and `gofmt`. |
| [Gallery](gallery/README.md) | Find every runnable example, rated Beginner, Intermediate or Advanced, with its expected output |
| [Playbook](playbook/README.md) | Follow six plays from finding the call to a recorded decision |
| [Reference](reference/README.md) | Look up a term, an error message, a first-day question or a route onward |

The labs below go deeper and use the pinned core. Authors adding pages follow [AUTHORING.md](AUTHORING.md).

## Set up the pinned core

Install [uv](https://docs.astral.sh/uv/) and Git. Python 3.13 works across the six lab environments. Installation downloads code and packages. Lesson execution uses local fixtures.

```sh
git clone https://github.com/contextplay-ai/contextplay.git core
git -C core checkout --detach "$(cat core.ref)"
(cd core && uv sync --locked --python 3.13)
```

[core.ref](core.ref) points to the exact core revision used for these labs. Run the commands from this tutorials checkout unless a lab says otherwise.

## 1. Try one edit in both scopes

```sh
core/.venv/bin/python tutorial.py
core/.venv/bin/python tutorial.py --workflow-first
```

![Replay the answer with an explicit or saved fact, or start from the exhibit name and run research first.](brand/replay-paths.svg)

| Check | Expected result |
| --- | --- |
| Baseline answer | Visitor information: Orbit opens at 10:30 in Hall B. |
| Candidate answer | Today: Orbit opens at 10:30 in Hall B. |
| Prompt steps | `answer` |
| Workflow steps | `research`, then `answer` |
| Baseline request | Matches between prompt and workflow scopes |
| Edited request | Matches between explicit input, workflow handoff, and saved input replay |
| Changed saved input | Rejected before inference |

Read [tutorial.py](tutorial.py) beside the report. An explicit prompt input works before any workflow has run. The workflow can supply the saved baseline call later. Its recorded request and release digest let the SDK verify reconstruction before applying a new edit. The shared `release` field identifies the original recipe, and each arm's `request_sha256` identifies the request that reached the selected writer.

Change `draft_prefix` in [config.yaml](config.yaml) and run again. Which answer and digest change? Then change `opening` and compare the research handoff with the explicit input. To try a different file without editing the supplied fixture, pass `--config PATH`.

## 2. Follow a framework lab

| Lab | What to inspect |
| --- | --- |
| [Plain Python](labs/python.md) | Follow a function handoff and count model calls |
| [LangGraph](labs/langgraph.md) | Inspect the research subgraph and tool node |
| [LangChain](labs/langchain.md) | Follow the chain and find the linked tool message |
| [Deep Agents](labs/deepagents.md) | Trace delegated research into the writer |
| [Google ADK](labs/adk.md) | Find the handoff in the agent session |
| [CrewAI](labs/crewai.md) | Find the research task context consumed by the writer |

Each framework lab uses the pinned core's native runtime and the same local catalog. Run workflow scope to inspect the tool and writer together. Run prompt scope to compare the isolated writer. Neither path sends the staged message. Keep ADK and CrewAI in their own environments.

## 3. Run the quick check

```sh
./scripts/check.sh
```

This runs both scope orders for the tutorial, then the plain Python and LangGraph lesson suites. If the core lives elsewhere, set `CONTEXTPLAY_CORE_DIR` to its checkout path. For an optional framework, run that lab's `examples.check` command in its own environment.

See the [core example guide](https://github.com/contextplay-ai/contextplay-examples) for observability, startup diagnostics, and standalone applications.

## License

[Apache License 2.0](LICENSE) · [Notices](NOTICE)
