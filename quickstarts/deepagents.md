# Deep Agents quickstart

**Beginner** · 20 minutes · Python 3.13, uv, Rust 1.89+ · offline

A tide board says North Pier low tide is at 06:40, and a deep agent says `Open the survey gate`. The survey team now wants to close it. Can you try that wording without editing the agents?

Everything on this page runs on your machine with synthetic data. No server, account or model key. Installs use the network once.

## What you will see

| Check | Expected result |
| --- | --- |
| Unchanged run | Open the survey gate at 06:40. |
| Observed run | Same answer, plus `graph=2, model=2` |
| Baseline answer | Open the survey gate at 06:40. |
| Candidate answer | Close the survey gate at 06:40. |
| Prompt scope steps | `writer` |
| Workflow scope steps | `root`, `extract`, `writer` |

## Before you begin

You need Git, [uv](https://docs.astral.sh/uv/), CPython 3.13 and Rust 1.89 or newer. The [version table](../start/before-you-begin.md#versions) says why each is needed. Deep Agents gets its own environment.

Clone the examples repository, or `cd` into the clone from another quickstart.

```sh
git clone https://github.com/contextplay-ai/contextplay-examples.git
cd contextplay-examples
```

From the repository root, create an environment with the pinned Deep Agents packages and the ContextPlay SDK from PyPI. The requirements file pins `deepagents==0.7.53`, `langgraph==1.3.3`, `langchain==1.7.0` and `langchain-core==1.9.5`.

```sh
uv venv --python 3.13 .venv-deepagents
uv pip install --python .venv-deepagents/bin/python -r deepagents/standalone/requirements.txt contextplay==0.1.0
```

Replay in step 3 needs the [planner](../reference/glossary.md#planner), a small Rust binary that checks each run against its [budget](../reference/glossary.md#budget). Install it once, in your home directory and outside any repository, then point `CONTEXTPLAY_PLANNER_EXECUTABLE` at it. Cargo compiles it from source: 10 to 15 seconds on a four-core test machine, plus the download. If another quickstart or the playbook installed it, run only the `export` line. Keep this shell open for the rest of the page.

```sh
cargo install --locked contextplay-plan --version 0.1.0 --root "$HOME/.contextplay-plan"
export CONTEXTPLAY_PLANNER_EXECUTABLE="$HOME/.contextplay-plan/bin/contextplay-plan"
```

## 1. Run it unchanged

In the [chain](https://github.com/contextplay-ai/contextplay-examples/blob/main/deepagents/standalone/chain.py), one deep agent calls `extract` to read the time and a second calls `write` to turn it into a gate instruction. The script does not import ContextPlay. Run it from the repository root.

```sh
.venv-deepagents/bin/python deepagents/standalone/chain.py
```

```text
Open the survey gate at 06:40.
```

The track's [team.py](https://github.com/contextplay-ai/contextplay-examples/blob/main/deepagents/standalone/team.py) adds a tool call and a delegated subagent. The [gallery](../gallery/README.md#standalone-scripts-team) lists its expected output.

## 2. Observe the same file

[Observation](../reference/glossary.md#observation) records metadata about calls: which calls ran and how often. It never records prompt text, tool results or answers. The `deepagents` profile in [observe.yaml](https://github.com/contextplay-ai/contextplay-examples/blob/main/scripts/observe.yaml) already knows where Deep Agents enters a workflow and a model.

```sh
.venv-deepagents/bin/python scripts/observe.py deepagents deepagents/standalone/chain.py
```

```text
Open the survey gate at 06:40.
ContextPlay deepagents · complete · graph=2, model=2 · dropped=0 · run <run id>
```

The answer is identical. The summary counts two agent graphs and two model calls. Observation alone never enables replay.

## 3. Change the context for one call

[Replay](../reference/glossary.md#replay) runs the chain again with an [edit](../reference/glossary.md#edit) applied. An edit changes one field of one [binding](../reference/glossary.md#binding), the named place where one call reads its context. Here the binding is `deepagents/writer`. The [writer](../reference/glossary.md#writer) is the `write` call, and the field is its instruction.

Run [prompt scope](../reference/glossary.md#prompt-scope). Only the writer runs, with `06:40` as its saved input. `--compare` runs the [baseline](../reference/glossary.md#baseline) beside the [candidate](../reference/glossary.md#candidate), each in its own process.

```sh
.venv-deepagents/bin/python scripts/replay.py deepagents prompt --compare
```

The report is JSON. These are the lines that matter.

```text
"scope": "prompt",
"result": "Open the survey gate at 06:40.",
"result": "Close the survey gate at 06:40.",
"inferences": 1,
```

The edit lives in [replay.yaml](https://github.com/contextplay-ai/contextplay-examples/blob/main/deepagents/standalone/replay.yaml) beside the script, as `base` and `draft`. `chain.py` is unchanged.

## 4. Run the full workflow

[Workflow scope](../reference/glossary.md#workflow-scope) starts at the entry `North Pier low tide: 06:40.` and runs the real Deep Agents code, so `extract` runs before the edited writer.

```sh
.venv-deepagents/bin/python scripts/replay.py deepagents workflow --compare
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

Each [arm](../reference/glossary.md#arm) lists the [steps](../reference/glossary.md#step) it ran in its [trace](../reference/glossary.md#trace). [`root`](../reference/glossary.md#root) is the script's entry function, `run`, which builds both deep agents and invokes them in turn; it is not a model call. `extract` and `writer` are the two model calls, and `writer` is the name the report gives the `write` function. [Inferences](../reference/glossary.md#inference) count model calls only, so `root` adds none.

Each arm also reports a `writer_request_sha256` [digest](../reference/glossary.md#digest). The candidate values match between the two reports, so the writer received the same request in both scopes. That says nothing about model quality. The [report guide](../start/read-the-report.md#field-names-by-tool) maps this field to the names other tools use.

## Add this to your own app

To observe an existing Deep Agents app without editing it, run it through `scripts/observe.py deepagents`, as in step 2.

To mark calls in code, add the hook. The Deep Agents hook is `CaptureMiddleware` from `contextplay.integrations.langchain`, created with `framework="deepagents"` and passed to `create_deep_agent` in the `middleware` list. [deepagents/prompt.py](https://github.com/contextplay-ai/contextplay-examples/blob/main/deepagents/prompt.py) does this for a museum writer. For subagents, `instrument` from `contextplay.integrations.deepagents` adds it to each child before the parent is built, as [deepagents/team.py](https://github.com/contextplay-ai/contextplay-examples/blob/main/deepagents/team.py) shows. Run the prompt example from the repository root.

```sh
.venv-deepagents/bin/python deepagents/prompt.py
```

```text
Visitor information: Orbit opens at 10:30 in Hall B.
ContextPlay events: model
```

The last line lists the kind of each recorded event: one model call.

Replay of your own code needs the shape of `chain.py`: an entry function that builds the workflow around two synchronous top-level model functions, and a reviewed `replay.yaml` that names all three. Other shapes need explicit replay integration. The [replay guide](https://github.com/contextplay-ai/contextplay-examples/blob/main/replay-checkout.md) explains both.

**Limit.** Run only reviewed, offline scripts. The launcher provides process separation, not an OS sandbox.

## If something went wrong

| Symptom | Likely cause | Fix |
| --- | --- | --- |
| `Experiment refused.` | `CONTEXTPLAY_PLANNER_EXECUTABLE` is unset in this shell, or the interpreter is not `.venv-deepagents` | [Experiment refused](../reference/troubleshooting.md#experiment-refused) |
| `No module named 'yaml'`, or `No package metadata was found for deepagents` | The command used `python3` or another track's environment, not `.venv-deepagents/bin/python` | [SDK not in this interpreter](../reference/troubleshooting.md#sdk-not-in-this-interpreter), [Package missing](../reference/troubleshooting.md#package-missing) |
| The report has only a `candidate` arm | `--compare` was left off | [Only one answer](../reference/troubleshooting.md#only-one-answer) |

## Next

- [Playbook](../playbook/README.md) turns these four steps into a procedure for a real change. Keep this clone and planner for it.
- [Gallery](../gallery/README.md) lists every Deep Agents example with its expected output.
- [Deep Agents lab](../labs/deepagents.md) traces delegated research into the writer. It needs a core checkout at the pinned revision.
