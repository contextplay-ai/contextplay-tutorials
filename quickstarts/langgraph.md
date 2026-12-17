# LangGraph quickstart

**Beginner** · 20 minutes · Python 3.13, uv, Rust 1.89+ · offline

A tide board says North Pier low tide is at 06:40, and the writer says `Open the survey gate`. The survey team now wants to close it. Can you try that wording without editing the graph?

Everything on this page runs on your machine with synthetic data. No server, account or model key. Installs use the network once. Each script brings its own offline chat model.

## What you will see

| Check | Expected result |
| --- | --- |
| Unchanged run | Open the survey gate at 06:40. |
| Observed run | Same answer, plus `graph=1, model=2` |
| Baseline answer | Open the survey gate at 06:40. |
| Candidate answer | Close the survey gate at 06:40. |
| Prompt scope steps | `writer` |
| Workflow scope steps | `root`, `extract`, `writer` |

## Before you begin

You need Git, [uv](https://docs.astral.sh/uv/), CPython 3.13 and Rust 1.89 or newer. The [version table](../start/before-you-begin.md#versions) says why each is needed.

Clone the examples repository, or `cd` into the clone from another quickstart.

```sh
git clone https://github.com/contextplay-ai/contextplay-examples.git
cd contextplay-examples
```

From the repository root, create an environment with the pinned LangGraph packages and the ContextPlay SDK from PyPI. Keep these exact versions.

```sh
uv venv --python 3.13 .venv-langgraph
uv pip install --python .venv-langgraph/bin/python -r langgraph/standalone/requirements.txt contextplay==0.1.0
```

Replay in step 3 needs the [planner](../reference/glossary.md#planner), a small Rust binary that checks each run against its [budget](../reference/glossary.md#budget). Install it once, in your home directory and outside any repository, then point `CONTEXTPLAY_PLANNER_EXECUTABLE` at it. Cargo compiles it from source: 10 to 15 seconds on a four-core test machine, plus the download. If another quickstart or the playbook installed it, run only the `export` line. Keep this shell open for the rest of the page.

```sh
cargo install --locked contextplay-plan --version 0.1.0 --root "$HOME/.contextplay-plan"
export CONTEXTPLAY_PLANNER_EXECUTABLE="$HOME/.contextplay-plan/bin/contextplay-plan"
```

## 1. Run it unchanged

The [chain](https://github.com/contextplay-ai/contextplay-examples/blob/main/langgraph/standalone/chain.py) is a native `StateGraph` with two model calls. `extract` reads the time from the board. `write` turns the time into a gate instruction. Run it from the repository root.

```sh
.venv-langgraph/bin/python langgraph/standalone/chain.py
```

```text
Open the survey gate at 06:40.
```

## 2. Observe the same file

[Observation](../reference/glossary.md#observation) records metadata about calls: which calls ran and how often. It never records prompt text or answers. The `langgraph` profile in [observe.yaml](https://github.com/contextplay-ai/contextplay-examples/blob/main/scripts/observe.yaml) already knows where LangGraph enters a graph and a chat model.

```sh
.venv-langgraph/bin/python scripts/observe.py langgraph langgraph/standalone/chain.py
```

```text
Open the survey gate at 06:40.
ContextPlay langgraph · complete · graph=1, model=2 · dropped=0 · run <run id>
```

The answer is identical. The summary counts one graph run and two model calls. Observation alone never enables replay.

## 3. Change the context for one call

[Replay](../reference/glossary.md#replay) runs the chain again with an [edit](../reference/glossary.md#edit) applied. An edit changes one field of one [binding](../reference/glossary.md#binding), the named place where one call reads its context. Here the binding is `langgraph/writer`. The [writer](../reference/glossary.md#writer) is the `write` call, and the field is its instruction.

Run [prompt scope](../reference/glossary.md#prompt-scope). Only the writer runs, with the saved time `06:40` as its input. `--compare` runs the [baseline](../reference/glossary.md#baseline) beside the [candidate](../reference/glossary.md#candidate), each in its own process.

```sh
.venv-langgraph/bin/python scripts/replay.py langgraph prompt --compare
```

The report is JSON. These are the lines that matter.

```text
"scope": "prompt",
"result": "Open the survey gate at 06:40.",
"result": "Close the survey gate at 06:40.",
"inferences": 1,
```

The edit lives in [replay.yaml](https://github.com/contextplay-ai/contextplay-examples/blob/main/langgraph/standalone/replay.yaml) beside the script, as `base` and `draft`. `chain.py` is unchanged.

## 4. Run the full workflow

[Workflow scope](../reference/glossary.md#workflow-scope) starts at the board entry `North Pier low tide: 06:40.` and builds the real graph, so `extract` runs before the edited writer.

```sh
.venv-langgraph/bin/python scripts/replay.py langgraph workflow --compare
```

```text
"scope": "workflow",
"result": "Open the survey gate at 06:40.",
"result": "Close the survey gate at 06:40.",
"inferences": 2,
```

## What you just saw

| Scope | Input | Steps per arm | Inferences per arm |
| --- | --- | --- | ---: |
| Prompt | `06:40` | writer | 1 |
| Workflow | `North Pier low tide: 06:40.` | root → extract → writer | 2 |

Each [arm](../reference/glossary.md#arm) lists the [steps](../reference/glossary.md#step) it ran in its [trace](../reference/glossary.md#trace). [`root`](../reference/glossary.md#root) is the script's entry function, `run`, which builds the graph and starts it; it is not a model call. `extract` and `writer` are the two model calls, and `writer` is the name the report gives the `write` function. [Inferences](../reference/glossary.md#inference) count model calls only, so `root` adds none.

Each arm also reports a `writer_request_sha256` [digest](../reference/glossary.md#digest). The candidate values match between the two reports, so the writer received the same request in both scopes. That says nothing about model quality. The [report guide](../start/read-the-report.md#field-names-by-tool) maps this field to the names other tools use.

## Add this to your own app

To observe an existing graph without editing it, run it through `scripts/observe.py langgraph`, as in step 2.

To mark one node in code, wrap it with `capture_node` before compiling. [langgraph/prompt.py](https://github.com/contextplay-ai/contextplay-examples/blob/main/langgraph/prompt.py) does this for a museum writer: `graph.add_node("writer", capture_node(lesson.observer, "writer", answer))`. The node must be asynchronous. Run it from the repository root.

```sh
.venv-langgraph/bin/python langgraph/prompt.py
```

```text
Visitor information: Orbit opens at 10:30 in Hall B.
ContextPlay events: task
```

Replay of your own graph needs the shape of `chain.py`: an entry function that builds a graph around two synchronous top-level model functions, and a reviewed `replay.yaml` that names all three. Other graph shapes need explicit replay integration. The [replay guide](https://github.com/contextplay-ai/contextplay-examples/blob/main/replay-checkout.md) explains both.

**Limit.** Run only reviewed, offline scripts. The launcher provides process separation, not an OS sandbox.

## If something went wrong

| Symptom | Likely cause | Fix |
| --- | --- | --- |
| `Experiment refused.` | `CONTEXTPLAY_PLANNER_EXECUTABLE` is unset in this shell, or the interpreter is not `.venv-langgraph` | [Experiment refused](../reference/troubleshooting.md#experiment-refused) |
| `No module named 'yaml'`, or `No package metadata was found for langgraph` | The command used `python3` or another track's environment, not `.venv-langgraph/bin/python` | [SDK not in this interpreter](../reference/troubleshooting.md#sdk-not-in-this-interpreter), [Package missing](../reference/troubleshooting.md#package-missing) |
| Observation stops before the script starts | An installed version differs from the profile pin | [Package version mismatch](../reference/troubleshooting.md#package-version-mismatch) |

## Next

- [Playbook](../playbook/README.md) uses this tide chain for a full procedure, including a changed input. Keep this clone and planner for it.
- [Gallery](../gallery/README.md) lists every LangGraph example with its expected output.
- [LangGraph lab](../labs/langgraph.md) inspects a research subgraph and tool node in the museum lessons. It needs a core checkout at the pinned revision.
