# Plain Python quickstart

**Beginner** · 15 minutes · Python 3.13, uv, Rust 1.89+ · offline

A parcel of glass laboratory jars needs a handling label, and the label step writes `FRAGILE`. Can you try `HANDLE GENTLY` without editing the script?

Everything on this page runs on your machine with synthetic data. No server, account or model key. Installs use the network once. The scripts use only the Python standard library.

## What you will see

| Check | Expected result |
| --- | --- |
| Unchanged run | FRAGILE \| Glass Laboratory Jars |
| Observed run | Same label, plus `model=2` |
| Baseline answer | FRAGILE \| Glass Laboratory Jars |
| Candidate answer | HANDLE GENTLY \| Glass Laboratory Jars |
| Prompt scope steps | `writer` |
| Workflow scope steps | `root`, `extract`, `writer` |

## Before you begin

You need Git, [uv](https://docs.astral.sh/uv/), CPython 3.13 and Rust 1.89 or newer. The [version table](../start/before-you-begin.md#versions) says why each is needed.

Clone the examples repository, or `cd` into the clone from another quickstart.

```sh
git clone https://github.com/contextplay-ai/contextplay-examples.git
cd contextplay-examples
```

From the repository root, create an environment and install the ContextPlay SDK from PyPI. The track's `requirements.txt` lists no framework.

```sh
uv venv --python 3.13 .venv-python
uv pip install --python .venv-python/bin/python -r python/standalone/requirements.txt contextplay==0.1.0
```

Replay in step 3 needs the [planner](../reference/glossary.md#planner), a small Rust binary that checks each run against its [budget](../reference/glossary.md#budget). Install it once, in your home directory and outside any repository, then point `CONTEXTPLAY_PLANNER_EXECUTABLE` at it. Cargo compiles it from source: 10 to 15 seconds on a four-core test machine, plus the download. If another quickstart or the playbook installed it, run only the `export` line. Keep this shell open for the rest of the page.

```sh
cargo install --locked contextplay-plan --version 0.1.0 --root "$HOME/.contextplay-plan"
export CONTEXTPLAY_PLANNER_EXECUTABLE="$HOME/.contextplay-plan/bin/contextplay-plan"
```

## 1. Run it unchanged

The [chain](https://github.com/contextplay-ai/contextplay-examples/blob/main/python/standalone/chain.py) has two model calls. `extract` tidies the parcel contents. `write` formats the label with an instruction. Run it from the repository root.

```sh
.venv-python/bin/python python/standalone/chain.py
```

```text
FRAGILE | Glass Laboratory Jars
```

## 2. Observe the same file

[Observation](../reference/glossary.md#observation) records metadata about calls: which calls ran and how often. It never records prompt text or answers. Plain Python has no standard model interface, so a small [YAML file](https://github.com/contextplay-ai/contextplay-examples/blob/main/python/standalone/observe.yaml) names the functions to count.

```sh
.venv-python/bin/python scripts/observe.py --config python/standalone/observe.yaml python python/standalone/chain.py
```

```text
FRAGILE | Glass Laboratory Jars
ContextPlay python · complete · model=2 · dropped=0 · run <run id>
```

The label is identical. The summary counts two model calls, `extract` and `write`. Observation alone never enables replay.

## 3. Change the context for one call

[Replay](../reference/glossary.md#replay) runs the chain again with an [edit](../reference/glossary.md#edit) applied. An edit changes one field of one [binding](../reference/glossary.md#binding), the named place where one call reads its context. Here the binding is `python/writer`. The [writer](../reference/glossary.md#writer) is the `write` call, and the field is its instruction.

Run [prompt scope](../reference/glossary.md#prompt-scope). Only `write` runs, with the saved text `Glass Laboratory Jars` as its input. `--compare` runs the [baseline](../reference/glossary.md#baseline) beside the [candidate](../reference/glossary.md#candidate), each in its own process.

```sh
.venv-python/bin/python scripts/replay.py python prompt --compare
```

The report is JSON. These are the lines that matter.

```text
"scope": "prompt",
"result": "FRAGILE | Glass Laboratory Jars",
"result": "HANDLE GENTLY | Glass Laboratory Jars",
"inferences": 1,
```

The edit lives in [replay.yaml](https://github.com/contextplay-ai/contextplay-examples/blob/main/python/standalone/replay.yaml) beside the script, as `base` and `draft`. `chain.py` is unchanged. Pass `--edit 'KEEP UPRIGHT'` to try other wording.

## 4. Run the full workflow

[Workflow scope](../reference/glossary.md#workflow-scope) starts at the raw entry `'  glass laboratory jars  '`, so `extract` runs before the edited `write`.

```sh
.venv-python/bin/python scripts/replay.py python workflow --compare
```

```text
"scope": "workflow",
"result": "FRAGILE | Glass Laboratory Jars",
"result": "HANDLE GENTLY | Glass Laboratory Jars",
"inferences": 2,
```

## What you just saw

| Scope | Input | Steps per arm | Inferences per arm |
| --- | --- | --- | ---: |
| Prompt | `Glass Laboratory Jars` | writer | 1 |
| Workflow | `'  glass laboratory jars  '` | root → extract → writer | 2 |

Each [arm](../reference/glossary.md#arm) lists the [steps](../reference/glossary.md#step) it ran in its [trace](../reference/glossary.md#trace). [`root`](../reference/glossary.md#root) is the chain's entry function, `run`, which calls the other two; it is not a model call. `extract` and `writer` are the two model calls, and `writer` is the name the report gives the `write` function. [Inferences](../reference/glossary.md#inference) count model calls only, so `root` adds none.

Each arm also reports a `writer_request_sha256` [digest](../reference/glossary.md#digest). The candidate values match between the two reports, so the writer received the same request in both scopes. That says nothing about label quality. The [report guide](../start/read-the-report.md#field-names-by-tool) maps this field to the names other tools use.

## Add this to your own app

To observe an existing script without editing it, copy [observe.yaml](https://github.com/contextplay-ai/contextplay-examples/blob/main/python/standalone/observe.yaml), replace the function names with yours, and run your script through `scripts/observe.py --config`, as in step 2.

To mark one call in code, wrap it in `observer.observed`. [python/prompt.py](https://github.com/contextplay-ai/contextplay-examples/blob/main/python/prompt.py) does this for a museum answer step: `with lesson.observer.observed("python", "model", "answer"):`. Run it from the repository root.

```sh
.venv-python/bin/python python/prompt.py
```

```text
Visitor information: Orbit opens at 10:30 in Hall B.
ContextPlay events: model
```

Replay of your own code needs the same shape as `chain.py`: an entry function that calls two synchronous top-level model functions, and a reviewed `replay.yaml` that names all three. Other shapes need explicit replay integration. The [replay guide](https://github.com/contextplay-ai/contextplay-examples/blob/main/replay-checkout.md) explains both.

**Limit.** Run only reviewed, offline scripts. The launcher provides process separation, not an OS sandbox.

## If something went wrong

| Symptom | Likely cause | Fix |
| --- | --- | --- |
| `Experiment refused.` | `CONTEXTPLAY_PLANNER_EXECUTABLE` is unset in this shell, or the interpreter is not `.venv-python` | [Experiment refused](../reference/troubleshooting.md#experiment-refused) |
| `No module named 'yaml'` or `No module named 'contextplay'` | The command used `python3`, not `.venv-python/bin/python` | [SDK not in this interpreter](../reference/troubleshooting.md#sdk-not-in-this-interpreter) |
| The report has only a `candidate` arm | `--compare` was left off | [Only one answer](../reference/troubleshooting.md#only-one-answer) |

## Next

- [Playbook](../playbook/README.md) turns these four steps into a procedure for a real change. Keep this clone and planner for it.
- [Gallery](../gallery/README.md) lists every Plain Python example with its expected output.
- [Plain Python lab](../labs/python.md) follows a function handoff in the museum lessons. It needs a core checkout at the pinned revision.
