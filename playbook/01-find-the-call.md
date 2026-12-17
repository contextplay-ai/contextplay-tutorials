# Find the call that owns the wording

**Beginner** · 10 minutes · Python 3.13 · offline

[Start here](../start/README.md) · [Quickstarts](../quickstarts/README.md) · [Playbook](README.md) · [Glossary](../reference/glossary.md)

The tide team prints **Field dispatch for North Pier: low tide at 06:40.** Three model calls and one tool run before that line appears. Which of them writes the words you want to change? Everything here runs on your machine with synthetic data. No server, account or model key.

## Goal

Name the one step that owns the final wording, using an [observation](../reference/glossary.md#observation) of the unchanged workflow and the source file.

## When to use it

Use this play before any edit. A wording change belongs to one call. If you edit a different call, the answer may not change, or something upstream changes instead.

## Steps

Run from the root of your `contextplay-examples` clone, with the environment from [Set up once](README.md#set-up-once).

### 1. Run the workflow unchanged

```sh
.venv-demo/bin/python langgraph/standalone/team.py
```

You should see **Field dispatch for North Pier: low tide at 06:40.**

### 2. Observe the same file

The observer runs the same script once and counts method entries. It records metadata only. It does not keep prompt text, tool results or model responses.

```sh
.venv-demo/bin/python scripts/observe.py --out team.json langgraph langgraph/standalone/team.py
```

```text
Field dispatch for North Pier: low tide at 06:40.
ContextPlay langgraph · complete · graph=1, model=3, tool=1 · dropped=0 · run <run id>
```

The answer is identical. The summary line says one graph, three model entries and one tool entry ran.

### 3. Read the order of the entries

The report keeps one event per entry, in the order they started.

```sh
.venv-demo/bin/python -c 'import json; print([e["kind"] for e in json.load(open("team.json"))["events"]])'
```

```text
['graph', 'model', 'tool', 'model', 'model']
```

The first model entry asks for the tool. The second reads the tool result. The last model entry starts after the tool has returned. That is the call that writes the final sentence.

### 4. Match the entry to the source

Open [team.py](https://github.com/contextplay-ai/contextplay-examples/blob/main/langgraph/standalone/team.py). The `dispatch` node calls a model created with `dispatch=True`. That model returns `Field dispatch for North Pier: ...`. The wording lives in that last call, not in the survey agent or the tool.

### 5. Find the same shape in the chain

The team has no replay profile. Its smaller sibling, `chain.py`, has the same last-call-writes pattern and a [replay profile](https://github.com/contextplay-ai/contextplay-examples/blob/main/langgraph/standalone/replay.yaml). Plays 2 to 4 edit it.

```sh
.venv-demo/bin/python scripts/observe.py langgraph langgraph/standalone/chain.py
```

```text
Open the survey gate at 06:40.
ContextPlay langgraph · complete · graph=1, model=2 · dropped=0 · run <run id>
```

In [chain.py](https://github.com/contextplay-ai/contextplay-examples/blob/main/langgraph/standalone/chain.py), the first call runs `extract` and reads the time. The second runs `write`, whose `instruction` defaults to `Open the survey gate`. The profile registers that second call as the [binding](../reference/glossary.md#binding) `langgraph/writer`. Its `instruction` is the field you will edit.

Delete `team.json` when you are done. The observer refuses to overwrite an existing report.

## Check

| Check | Expected result |
| --- | --- |
| Team answer, with and without observation | Field dispatch for North Pier: low tide at 06:40. |
| Team summary line | `graph=1, model=3, tool=1` |
| Entry order in `team.json` | `graph`, `model`, `tool`, `model`, `model` |
| Chain answer | Open the survey gate at 06:40. |
| Chain summary line | `graph=1, model=2` |
| Step that owns the chain wording | `write`, registered as `langgraph/writer` |

## If it does not match

- The observer stops before the script with a version message: the installed LangGraph or LangChain Core differs from the pin. See [package version mismatch](../reference/troubleshooting.md#package-version-mismatch).
- `team.json` already exists: choose a new name or delete the old file.
- A missing module or the wrong interpreter: see [wrong Python](../reference/troubleshooting.md#wrong-python) and [package missing](../reference/troubleshooting.md#package-missing).

**Limit.** Observation shows that a call started. It does not show what the call received or returned, and it never grants replay. Replay needs approved inputs and a way to reconstruct the call, which the replay profile supplies.

## What to record

Write down the step you chose and why, in the [decision record](decision-record.md) under **Target**:

- Workflow and file: `langgraph/standalone/chain.py`
- Binding and field: `langgraph/writer`, `instruction`
- Evidence for the choice: the observe summary line and the entry order
- Current value (the release): `Open the survey gate`

## Next

[Play 2: Try the edit on one call](02-edit-one-call.md) · [Read the report](../start/read-the-report.md) · [Playbook](README.md)
