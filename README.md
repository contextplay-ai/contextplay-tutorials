<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="brand/lockup-reverse.svg">
    <img src="brand/lockup.svg" width="248" alt="ContextPlay">
  </picture>
</p>

# ContextPlay tutorials

**Change the context. Keep the code.** Change one instruction of an app, run the old and the new version, and read both answers side by side.

[Core](https://github.com/contextplay-ai/contextplay) · [Documentation](https://contextplay-ai.github.io/contextplay/docs/) · [Examples](https://github.com/contextplay-ai/contextplay-examples)

## Your first step

Do [your first replay](start/first-replay.md). In 10 minutes you change one instruction of a small museum help desk and compare the two answers on your own machine. You need Git and Python 3.11 or later. No account, server or model key.

To look before you install, try the same edit [in your browser](https://contextplay-ai.github.io/contextplay/docs/).

## Then choose one

| You want to | Open | You need |
| --- | --- | --- |
| Try it on a real Claude or OpenAI model | [Pick your framework](quickstarts/README.md) | 5 minutes and your own key |
| Build an app like yours, step by step | [Example gallery](gallery/README.md) | 10 to 20 minutes for each app and your own key |
| Take one edit from idea to decision | [Playbook](playbook/README.md) | 45 minutes and your own Anthropic key. The last play also needs Rust |

[Start here](start/README.md) explains the idea on one page. [Reference](reference/README.md) has the glossary, the FAQ and help with errors.

## Go deeper with the labs

You can leave this part for later. The labs run ContextPlay from source, at a pinned revision, and look inside each framework's own runtime. They use a synthetic museum catalog and an offline stand-in for the model, so they need no key.

### Set up the pinned core

Work in your clone of this repository, the `contextplay-tutorials` folder of [your first replay](start/first-replay.md#1-install-and-run). If you have none, make it:

```sh
git clone https://github.com/contextplay-ai/contextplay-tutorials.git
cd contextplay-tutorials
```

You also need [uv](https://docs.astral.sh/uv/). These lines fetch ContextPlay at the revision named in [core.ref](core.ref) and install it for Python 3.13, which works for all six labs. They need the network. The lessons run offline.

```sh
git clone https://github.com/contextplay-ai/contextplay.git core
git -C core checkout --detach "$(cat core.ref)"
(cd core && uv sync --locked --python 3.13)
```

Run the other commands of this part from the same folder, unless a lab says otherwise.

### 1. Try one edit in both scopes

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

### 2. Follow a framework lab

| Lab | What to inspect |
| --- | --- |
| [Plain Python](labs/python.md) | Follow a function handoff and count model calls |
| [LangGraph](labs/langgraph.md) | Inspect the research subgraph and tool node |
| [LangChain](labs/langchain.md) | Follow the chain and find the linked tool message |
| [Deep Agents](labs/deepagents.md) | Trace delegated research into the writer |
| [Google ADK](labs/adk.md) | Find the handoff in the agent session |
| [CrewAI](labs/crewai.md) | Find the research task context consumed by the writer |

Each framework lab uses the pinned core's native runtime and the same local catalog. Run workflow scope to inspect the tool and writer together. Run prompt scope to compare the isolated writer. Neither path sends the staged message. Keep ADK and CrewAI in their own environments.

### 3. Run the quick check

```sh
./scripts/check.sh
```

This runs both scope orders for the tutorial, then the plain Python and LangGraph lesson suites. If the core lives elsewhere, set `CONTEXTPLAY_CORE_DIR` to its checkout path. For an optional framework, run that lab's `examples.check` command in its own environment.

See the [core example guide](https://github.com/contextplay-ai/contextplay-examples) for observability, startup diagnostics, and standalone applications.

Authors who add pages follow [AUTHORING.md](AUTHORING.md).

## License

[Apache License 2.0](LICENSE) · [Notices](NOTICE)
