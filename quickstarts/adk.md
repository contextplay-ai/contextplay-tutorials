# Google ADK quickstart

**Beginner** · 20 minutes · Python 3.13, uv, Rust 1.89+ · offline

A repair shop needs two Gasket kit GX-42 units, and an ADK writer agent starts its note with `Dispatch note`. The shop wants `Priority dispatch` instead. Can you try that wording without editing the agents?

Everything on this page runs on your machine with synthetic data. No server, account or model key. Installs use the network once.

## What you will see

| Check | Expected result |
| --- | --- |
| Unchanged run | Dispatch note: Reserve two Gasket kit GX-42 units. |
| Observed run | Same answer, plus `agent=3, model=2` |
| Baseline answer | Dispatch note: Reserve two Gasket kit GX-42 units. |
| Candidate answer | Priority dispatch: Reserve two Gasket kit GX-42 units. |
| Prompt scope steps | `writer` |
| Workflow scope steps | `root`, `extract`, `writer` |

## Before you begin

You need Git, [uv](https://docs.astral.sh/uv/), CPython 3.13 and Rust 1.89 or newer. The [version table](../start/before-you-begin.md#versions) says why each is needed. Google ADK gets its own environment, without CrewAI. See [ADK and CrewAI conflict](../reference/troubleshooting.md#adk-and-crewai-conflict).

Clone the examples repository, or `cd` into the clone from another quickstart.

```sh
git clone https://github.com/contextplay-ai/contextplay-examples.git
cd contextplay-examples
```

From the repository root, create an environment with the pinned Google ADK packages and the ContextPlay SDK from PyPI. The requirements file pins `google-adk==2.16.1`.

```sh
uv venv --python 3.13 .venv-adk
uv pip install --python .venv-adk/bin/python -r adk/standalone/requirements.txt contextplay==0.1.0
```

Replay in step 3 needs the [planner](../reference/glossary.md#planner), a small Rust binary that checks each run against its [budget](../reference/glossary.md#budget). Install it once, in your home directory and outside any repository, then point `CONTEXTPLAY_PLANNER_EXECUTABLE` at it. Cargo compiles it from source: 10 to 15 seconds on a four-core test machine, plus the download. If another quickstart or the playbook installed it, run only the `export` line. Keep this shell open for the rest of the page.

```sh
cargo install --locked contextplay-plan --version 0.1.0 --root "$HOME/.contextplay-plan"
export CONTEXTPLAY_PLANNER_EXECUTABLE="$HOME/.contextplay-plan/bin/contextplay-plan"
```

## 1. Run it unchanged

In the [chain](https://github.com/contextplay-ai/contextplay-examples/blob/main/adk/standalone/chain.py), an extractor agent calls `extract` and stores a reservation in session state, and a writer agent calls `write` to draft the note from it. The script does not import ContextPlay. Run it from the repository root.

```sh
.venv-adk/bin/python adk/standalone/chain.py
```

```text
Dispatch note: Reserve two Gasket kit GX-42 units.
```

Google ADK also prints a `DeprecationWarning` for `SequentialAgent` and two `Skipping missing token usage metadata` lines. Both are expected. The offline model reports no token counts. The track's [team.py](https://github.com/contextplay-ai/contextplay-examples/blob/main/adk/standalone/team.py) adds a coordinator and a tool call. The [gallery](../gallery/README.md#standalone-scripts-team) lists its expected output.

## 2. Observe the same file

[Observation](../reference/glossary.md#observation) records metadata about calls: which calls ran and how often. It never records prompt text, tool results or answers. The `adk` profile in [observe.yaml](https://github.com/contextplay-ai/contextplay-examples/blob/main/scripts/observe.yaml) already knows where Google ADK enters a workflow and a model.

```sh
.venv-adk/bin/python scripts/observe.py adk adk/standalone/chain.py
```

```text
Dispatch note: Reserve two Gasket kit GX-42 units.
ContextPlay google-adk · complete · agent=3, model=2 · dropped=0 · run <run id>
```

The answer is identical. The summary counts three agents (the `repair_chain` sequence, the extractor and the writer) and two model calls. Observation alone never enables replay.

## 3. Change the context for one call

[Replay](../reference/glossary.md#replay) runs the chain again with an [edit](../reference/glossary.md#edit) applied. An edit changes one field of one [binding](../reference/glossary.md#binding), the named place where one call reads its context. Here the binding is `adk/writer`. The [writer](../reference/glossary.md#writer) is the `write` call, and the field is its instruction.

Run [prompt scope](../reference/glossary.md#prompt-scope). Only the writer runs, with `Reserve two Gasket kit GX-42 units.` as its saved input. `--compare` runs the [baseline](../reference/glossary.md#baseline) beside the [candidate](../reference/glossary.md#candidate), each in its own process.

```sh
.venv-adk/bin/python scripts/replay.py adk prompt --compare
```

The report is JSON. These are the lines that matter.

```text
"scope": "prompt",
"result": "Dispatch note: Reserve two Gasket kit GX-42 units.",
"result": "Priority dispatch: Reserve two Gasket kit GX-42 units.",
"inferences": 1,
```

The edit lives in [replay.yaml](https://github.com/contextplay-ai/contextplay-examples/blob/main/adk/standalone/replay.yaml) beside the script, as `base` and `draft`. `chain.py` is unchanged.

## 4. Run the full workflow

[Workflow scope](../reference/glossary.md#workflow-scope) starts at the entry `Gasket kit GX-42: 2` and runs the real Google ADK code, so the extractor runs before the edited writer.

```sh
.venv-adk/bin/python scripts/replay.py adk workflow --compare
```

```text
"scope": "workflow",
"result": "Dispatch note: Reserve two Gasket kit GX-42 units.",
"result": "Priority dispatch: Reserve two Gasket kit GX-42 units.",
"inferences": 2,
```

## What you just saw

| Scope | Input | Steps per arm | Inferences per arm |
| --- | --- | --- | ---: |
| Prompt | `Reserve two Gasket kit GX-42 units.` | writer | 1 |
| Workflow | `Gasket kit GX-42: 2` | root → extract → writer | 2 |

Each [arm](../reference/glossary.md#arm) lists the [steps](../reference/glossary.md#step) it ran in its [trace](../reference/glossary.md#trace). [`root`](../reference/glossary.md#root) is the script's entry function, `run`, which builds both agents and runs them in an in-memory session; it is not a model call. `extract` and `writer` are the two model calls, and `writer` is the name the report gives the `write` function. [Inferences](../reference/glossary.md#inference) count model calls only, so `root` adds none.

Each arm also reports a `writer_request_sha256` [digest](../reference/glossary.md#digest). The candidate values match between the two reports, so the writer received the same request in both scopes. That says nothing about model quality. The [report guide](../start/read-the-report.md#field-names-by-tool) maps this field to the names other tools use.

## Add this to your own app

To observe an existing Google ADK app without editing it, run it through `scripts/observe.py adk`, as in step 2.

To mark calls in code, add the hook. The Google ADK hook is `Callbacks` from `contextplay.integrations.google_adk`. Create it with an `Observer` and pass its model and tool callbacks, such as `before_model_callback`, to each `LlmAgent`. Wrap the runner's event stream with `observe_events`. [adk/prompt.py](https://github.com/contextplay-ai/contextplay-examples/blob/main/adk/prompt.py) shows both. Run it from the repository root.

```sh
.venv-adk/bin/python adk/prompt.py
```

```text
Visitor information: Orbit opens at 10:30 in Hall B.
ContextPlay events: model, model, agent
```

The last line lists the kind of each recorded event. A `Skipping missing token usage metadata` line comes first and is expected.

Replay of your own code needs the shape of `chain.py`: an entry function that builds the workflow around two synchronous top-level model functions, and a reviewed `replay.yaml` that names all three. Other shapes need explicit replay integration. The [replay guide](https://github.com/contextplay-ai/contextplay-examples/blob/main/replay-checkout.md) explains both.

**Limit.** Run only reviewed, offline scripts. The launcher provides process separation, not an OS sandbox.

## If something went wrong

| Symptom | Likely cause | Fix |
| --- | --- | --- |
| `Experiment refused.` | `CONTEXTPLAY_PLANNER_EXECUTABLE` is unset in this shell, or the interpreter is not `.venv-adk` | [Experiment refused](../reference/troubleshooting.md#experiment-refused) |
| `No module named 'yaml'`, or `No package metadata was found for google-adk` | The command used `python3` or another track's environment, not `.venv-adk/bin/python` | [SDK not in this interpreter](../reference/troubleshooting.md#sdk-not-in-this-interpreter), [Package missing](../reference/troubleshooting.md#package-missing) |
| The report has only a `candidate` arm | `--compare` was left off | [Only one answer](../reference/troubleshooting.md#only-one-answer) |

## Next

- [Playbook](../playbook/README.md) turns these four steps into a procedure for a real change. Keep this clone and planner for it.
- [Gallery](../gallery/README.md) lists every Google ADK example with its expected output.
- [Google ADK lab](../labs/adk.md) finds the handoff in the agent session. It needs a core checkout at the pinned revision.
