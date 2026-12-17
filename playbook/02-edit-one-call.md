# Try the edit on one call

**Beginner** · 10 minutes · Python 3.13 · Rust planner · offline

[Start here](../start/README.md) · [Quickstarts](../quickstarts/README.md) · [Playbook](README.md) · [Glossary](../reference/glossary.md)

The writer receives `06:40` and says **Open the survey gate at 06:40.** You want it to say close. Can you try that wording on the writer alone, without running the extraction step? Everything here runs on your machine with synthetic data. No server, account or model key.

## Goal

Run the [baseline](../reference/glossary.md#baseline) and the [candidate](../reference/glossary.md#candidate) for one [edit](../reference/glossary.md#edit) in [prompt scope](../reference/glossary.md#prompt-scope): only the selected call runs, with a fixed input.

## When to use it

Use prompt scope first when you only want to know what the new wording does to one call. It is the cheapest check: one inference per arm, and nothing upstream runs.

## Steps

Run from the root of your `contextplay-examples` clone, with the environment and `CONTEXTPLAY_PLANNER_EXECUTABLE` from [Set up once](README.md#set-up-once).

### 1. Confirm the unchanged answer

```sh
.venv-demo/bin/python langgraph/standalone/chain.py
```

You should see **Open the survey gate at 06:40.** This is the [release](../reference/glossary.md#release): the approved context in use today.

### 2. Replay the writer with the draft

The [profile](../reference/glossary.md#profile) already holds a [draft](../reference/glossary.md#draft), `Close the survey gate`, and a fixed writer input, `06:40`. `--compare` also runs the baseline, each arm in its own fresh process.

```sh
.venv-demo/bin/python scripts/replay.py langgraph prompt --compare > prompt.json
```

The launcher asks the [planner](../reference/glossary.md#planner) for permission first. If the planner refuses, nothing runs.

### 3. Read the arms

```sh
.venv-demo/bin/python -c 'import json; r = json.load(open("prompt.json")); print(r["scope"], r["budget"]); [print(k, a["result"], a["trace"], a["inferences"]) for k, a in r["arms"].items()]'
```

```text
prompt 2
baseline Open the survey gate at 06:40. ['writer'] 1
candidate Close the survey gate at 06:40. ['writer'] 1
```

Only the writer ran in each arm. The extraction step stayed untouched. The [budget](../reference/glossary.md#budget) of 2 is one inference per arm.

### 4. Try your own wording

`--edit` replaces the draft for one run. It does not change the profile or the script.

```sh
.venv-demo/bin/python scripts/replay.py langgraph prompt --edit 'Lock the survey gate' --compare > lock.json
.venv-demo/bin/python -c 'import json; print(json.load(open("lock.json"))["arms"]["candidate"]["result"])'
```

```text
Lock the survey gate at 06:40.
```

Keep `prompt.json` for play 3. Delete `lock.json` when you are done.

## Check

| Scope | Arm | Answer | Trace | Inferences |
| --- | --- | --- | --- | ---: |
| Prompt | Baseline | Open the survey gate at 06:40. | `writer` | 1 |
| Prompt | Candidate | Close the survey gate at 06:40. | `writer` | 1 |
| Prompt | Candidate with `--edit 'Lock the survey gate'` | Lock the survey gate at 06:40. | `writer` | 1 |

The report also carries `release`, the [digest](../reference/glossary.md#digest) of the release value in the profile, and `arms.<arm>.writer_request_sha256`, the digest of the exact request the writer received. The two arms have different request digests, because the instruction differs.

## If it does not match

- **Experiment refused. Check the pinned script, dependencies, planner, inputs and budget.** The most common cause is an unset or wrong `CONTEXTPLAY_PLANNER_EXECUTABLE`. See [planner not found](../reference/troubleshooting.md#planner-not-found) and [experiment refused](../reference/troubleshooting.md#experiment-refused).
- Only the candidate appears: `--compare` is missing. See [only one answer](../reference/troubleshooting.md#only-one-answer).
- The script or a package changed: the profile pins the SHA-256 of `chain.py` and the exact LangGraph and LangChain Core versions. A copy you edited is refused on purpose.

**Limit.** A different answer shows that the instruction reached the writer. It says nothing about model quality, and this fixture's model is deterministic and offline.

## What to record

In the [decision record](decision-record.md) under **Prompt scope**, copy:

- `scope`, `budget` and `release` from `prompt.json`
- `arms.baseline.result` and `arms.candidate.result`
- `arms.candidate.trace` and `arms.candidate.inferences`
- the draft text you tried, and whether the candidate says what you intended

## Next

[Play 3: Run the full workflow](03-run-the-workflow.md) · [Read the report](../start/read-the-report.md) · [Playbook](README.md)
