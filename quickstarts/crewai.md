# CrewAI quickstart

**Beginner** · 20 minutes · Python 3.13 only, uv, Rust 1.89+ · offline

A repair shop needs two Gasket kit GX-42 units, and a CrewAI writer task starts its note with `Dispatch note`. The shop wants `Priority dispatch` instead. Can you try that wording without editing the crew?

Everything on this page runs on your machine with synthetic data. No server, account or model key. Installs use the network once.

## What you will see

| Check | Expected result |
| --- | --- |
| Unchanged run | Dispatch note: Reserve two Gasket kit GX-42 units. |
| Observed run | Same answer, plus `agent=2, graph=1, model=2, task=2` |
| Baseline answer | Dispatch note: Reserve two Gasket kit GX-42 units. |
| Candidate answer | Priority dispatch: Reserve two Gasket kit GX-42 units. |
| Prompt scope steps | `writer` |
| Workflow scope steps | `root`, `extract`, `writer` |

## Before you begin

You need Git, [uv](https://docs.astral.sh/uv/), CPython 3.13 and Rust 1.89 or newer. The [version table](../start/before-you-begin.md#versions) says why each is needed. The CrewAI examples accept Python 3.13 only. CrewAI gets its own environment, apart from Google ADK. See [ADK and CrewAI conflict](../reference/troubleshooting.md#adk-and-crewai-conflict).

Clone the examples repository, or `cd` into the clone from another quickstart.

```sh
git clone https://github.com/contextplay-ai/contextplay-examples.git
cd contextplay-examples
```

From the repository root, create an environment with the pinned CrewAI packages and the ContextPlay SDK from PyPI. The requirements file pins `crewai==1.15.52`.

```sh
uv venv --python 3.13 .venv-crewai
uv pip install --python .venv-crewai/bin/python -r crewai/standalone/requirements.txt contextplay==0.1.0
```

Replay in step 3 needs the [planner](../reference/glossary.md#planner), a small Rust binary that checks each run against its [budget](../reference/glossary.md#budget). Install it once, in your home directory and outside any repository, then point `CONTEXTPLAY_PLANNER_EXECUTABLE` at it. Cargo compiles it from source: 10 to 15 seconds on a four-core test machine, plus the download. If another quickstart or the playbook installed it, run only the `export` line. Keep this shell open for the rest of the page.

```sh
cargo install --locked contextplay-plan --version 0.1.0 --root "$HOME/.contextplay-plan"
export CONTEXTPLAY_PLANNER_EXECUTABLE="$HOME/.contextplay-plan/bin/contextplay-plan"
```

## 1. Run it unchanged

The scripts and the replay launcher already switch off CrewAI telemetry and tracing. Set the same variables as the examples CI, in the shell that holds the planner variable.

```sh
export CREWAI_DISABLE_TELEMETRY=true
export CREWAI_TRACING_ENABLED=false
export OTEL_SDK_DISABLED=true
```

In the [chain](https://github.com/contextplay-ai/contextplay-examples/blob/main/crewai/standalone/chain.py), an extraction task calls `extract` and task context carries its reservation to a writer task, which calls `write`. The script does not import ContextPlay. Run it from the repository root.

```sh
.venv-crewai/bin/python crewai/standalone/chain.py
```

```text
Dispatch note: Reserve two Gasket kit GX-42 units.
```

The `Using an approximate input token count` log lines are expected. The offline model reports no token counts. The track's [team.py](https://github.com/contextplay-ai/contextplay-examples/blob/main/crewai/standalone/team.py) adds a researcher with a tool call. The [gallery](../gallery/README.md#standalone-scripts-team) lists its expected output.

## 2. Observe the same file

[Observation](../reference/glossary.md#observation) records metadata about calls: which calls ran and how often. It never records prompt text, tool results or answers. The `crewai` profile in [observe.yaml](https://github.com/contextplay-ai/contextplay-examples/blob/main/scripts/observe.yaml) already knows where CrewAI enters a workflow and a model.

```sh
.venv-crewai/bin/python scripts/observe.py crewai crewai/standalone/chain.py
```

```text
Dispatch note: Reserve two Gasket kit GX-42 units.
ContextPlay crewai · complete · agent=2, graph=1, model=2, task=2 · dropped=0 · run <run id>
```

The answer is identical. The summary counts one crew, two tasks, two agents and two model calls. Observation alone never enables replay.

## 3. Change the context for one call

[Replay](../reference/glossary.md#replay) runs the chain again with an [edit](../reference/glossary.md#edit) applied. An edit changes one field of one [binding](../reference/glossary.md#binding), the named place where one call reads its context. Here the binding is `crewai/writer`. The [writer](../reference/glossary.md#writer) is the `write` call, and the field is its instruction.

Run [prompt scope](../reference/glossary.md#prompt-scope). Only the writer runs, with `Reserve two Gasket kit GX-42 units.` as its saved input. `--compare` runs the [baseline](../reference/glossary.md#baseline) beside the [candidate](../reference/glossary.md#candidate), each in its own process.

```sh
.venv-crewai/bin/python scripts/replay.py crewai prompt --compare
```

The report is JSON. These are the lines that matter.

```text
"scope": "prompt",
"result": "Dispatch note: Reserve two Gasket kit GX-42 units.",
"result": "Priority dispatch: Reserve two Gasket kit GX-42 units.",
"inferences": 1,
```

The edit lives in [replay.yaml](https://github.com/contextplay-ai/contextplay-examples/blob/main/crewai/standalone/replay.yaml) beside the script, as `base` and `draft`. `chain.py` is unchanged.

## 4. Run the full workflow

[Workflow scope](../reference/glossary.md#workflow-scope) starts at the entry `Gasket kit GX-42: 2` and runs the real CrewAI code, so the extraction task runs before the edited writer.

```sh
.venv-crewai/bin/python scripts/replay.py crewai workflow --compare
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

Each [arm](../reference/glossary.md#arm) lists the [steps](../reference/glossary.md#step) it ran in its [trace](../reference/glossary.md#trace). [`root`](../reference/glossary.md#root) is the script's entry function, `run`, which builds the crew and calls `kickoff`; it is not a model call. `extract` and `writer` are the two model calls, and `writer` is the name the report gives the `write` function. [Inferences](../reference/glossary.md#inference) count model calls only, so `root` adds none.

Each arm also reports a `writer_request_sha256` [digest](../reference/glossary.md#digest). The candidate values match between the two reports, so the writer received the same request in both scopes. That says nothing about model quality. The [report guide](../start/read-the-report.md#field-names-by-tool) maps this field to the names other tools use.

## Add this to your own app

To observe an existing CrewAI app without editing it, run it through `scripts/observe.py crewai`, as in step 2.

To mark calls in code, add the hook. The CrewAI hook is the scoped `Listener` from `contextplay.integrations.crewai`. Create it with an `Observer`, a run ID and the crew, tasks, agents and model, then call `crew.kickoff` inside `with listen(listener):`. Events are recorded only inside that block. [crewai/prompt.py](https://github.com/contextplay-ai/contextplay-examples/blob/main/crewai/prompt.py) shows it. Run it from the repository root.

```sh
.venv-crewai/bin/python crewai/prompt.py
```

```text
Visitor information: Orbit opens at 10:30 in Hall B.
ContextPlay events: graph, task, agent, model, model, agent, task, graph
```

The last line lists the kind of each recorded event. The token count, `HTTP Request` and `OpenAI API usage` lines before it are expected. The request goes to an in-process mock transport at `fixture.invalid`, so nothing leaves your machine.

Replay of your own code needs the shape of `chain.py`: an entry function that builds the workflow around two synchronous top-level model functions, and a reviewed `replay.yaml` that names all three. Other shapes need explicit replay integration. The [replay guide](https://github.com/contextplay-ai/contextplay-examples/blob/main/replay-checkout.md) explains both.

**Limit.** Run only reviewed, offline scripts. The launcher provides process separation, not an OS sandbox.

## If something went wrong

| Symptom | Likely cause | Fix |
| --- | --- | --- |
| `Experiment refused.` | `CONTEXTPLAY_PLANNER_EXECUTABLE` is unset in this shell, or the interpreter is not `.venv-crewai` | [Experiment refused](../reference/troubleshooting.md#experiment-refused) |
| `No module named 'yaml'`, or `No package metadata was found for crewai` | The command used `python3` or another track's environment, not `.venv-crewai/bin/python` | [SDK not in this interpreter](../reference/troubleshooting.md#sdk-not-in-this-interpreter), [Package missing](../reference/troubleshooting.md#package-missing) |
| The report has only a `candidate` arm | `--compare` was left off | [Only one answer](../reference/troubleshooting.md#only-one-answer) |

## Next

- [Playbook](../playbook/README.md) turns these four steps into a procedure for a real change. Keep this clone and planner for it.
- [Gallery](../gallery/README.md) lists every CrewAI example with its expected output.
- [CrewAI lab](../labs/crewai.md) finds the research context the writer consumes. It needs a core checkout at the pinned revision.
