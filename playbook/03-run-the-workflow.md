# Run the full workflow

**Beginner** · 10 minutes · Python 3.13 · Rust planner · offline

[Start here](../start/README.md) · [Quickstarts](../quickstarts/README.md) · [Playbook](README.md) · [Glossary](../reference/glossary.md)

In play 2 you handed the writer `06:40` yourself. In the real graph, the extraction step reads that time from **North Pier low tide: 06:40.** first. Does the edited writer still get the same request when the graph supplies it? Everything here runs on your machine with synthetic data. No server, account or model key.

## Goal

Run the same edit in [workflow scope](../reference/glossary.md#workflow-scope): start at the workflow entry, let the upstream step run, then compare the writer's request with the one from prompt scope.

## When to use it

Use workflow scope after prompt scope looks right. It shows what the edited call receives from real upstream steps, which a fixed input can hide.

## Steps

Run from the root of your `contextplay-examples` clone, with the environment and `CONTEXTPLAY_PLANNER_EXECUTABLE` from [Set up once](README.md#set-up-once). You need `prompt.json` from [play 2](02-edit-one-call.md).

### 1. Replay from the workflow entry

```sh
.venv-demo/bin/python scripts/replay.py langgraph workflow --compare > workflow.json
```

Each arm builds and runs the real graph in a fresh process. The planner allows four inferences for this comparison: two per arm.

### 2. Read the arms

```sh
.venv-demo/bin/python -c 'import json; r = json.load(open("workflow.json")); print(r["scope"], r["budget"]); [print(k, a["result"], a["trace"], a["inferences"]) for k, a in r["arms"].items()]'
```

```text
workflow 4
baseline Open the survey gate at 06:40. ['root', 'extract', 'writer'] 2
candidate Close the survey gate at 06:40. ['root', 'extract', 'writer'] 2
```

`root` is the graph entry, `run`. It is not a model call. `extract` and `writer` are the two inferences.

### 3. Compare the two scopes

A [digest](../reference/glossary.md#digest) is the SHA-256 of a request. Equal digests mean the writer received the same binding, text and instruction.

```sh
.venv-demo/bin/python -c 'import json; p, w = (json.load(open(f)) for f in ("prompt.json", "workflow.json")); [print(k, p["arms"][k]["writer_request_sha256"] == w["arms"][k]["writer_request_sha256"]) for k in ("baseline", "candidate")]; print("release", p["release"] == w["release"])'
```

```text
baseline True
candidate True
release True
```

The writer's request is the same in both scopes, for both arms. The two `release` values match, so both reports compare against the same release. Each is a digest of the profile's `base` value, so it does not show whether the release changed somewhere else in the meantime.

## Check

| Scope | Input | Trace per arm | Inferences per arm | Budget |
| --- | --- | --- | ---: | ---: |
| Prompt | `06:40` | `writer` | 1 | 2 |
| Workflow | `North Pier low tide: 06:40.` | `root` → `extract` → `writer` | 2 | 4 |

| Check | Expected result |
| --- | --- |
| Workflow baseline answer | Open the survey gate at 06:40. |
| Workflow candidate answer | Close the survey gate at 06:40. |
| Baseline `writer_request_sha256`, prompt and workflow | Match |
| Candidate `writer_request_sha256`, prompt and workflow | Match |
| `release`, prompt and workflow (same release compared) | Match |

## If it does not match

- **Experiment refused.** with a workflow comparison: the profile's `max_inferences` must be at least four. See [experiment refused](../reference/troubleshooting.md#experiment-refused).
- The digests differ: you probably ran play 2 with `--edit` or `--input`. Run both scopes with the same draft and input, then compare again.
- `prompt.json` is missing: repeat step 2 of [play 2](02-edit-one-call.md).

**Limit.** Matching digests show that the writer received the same request in both scopes. They say nothing about model quality. A workflow comparison runs each arm once and never retries. An interrupted arm produces no report.

## What to record

In the [decision record](decision-record.md) under **Workflow scope**, copy:

- `scope` and `budget` from `workflow.json`
- both arms' `result`, `trace` and `inferences`
- whether `writer_request_sha256` matched across scopes for each arm, as `yes` or `no`
- whether `release` matched

Keep `prompt.json` and `workflow.json` for play 5.

## Next

[Play 4: Change the input, keep the edit](04-change-the-input.md) · [Scope in the glossary](../reference/glossary.md#scope) · [Playbook](README.md)
