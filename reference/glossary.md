# Glossary

**Reference** · 30 words · read as needed

The first 18 words are all you need for the start pages, the quickstarts and the plays. Each entry says what the word means and where you can see it in use. The [handbook glossary](https://contextplay-ai.github.io/contextplay/docs/handbook/glossary.html) has more, such as the words of the command line and the team service.

[Arm](#arm) · [Baseline](#baseline) · [Candidate](#candidate) · [Context](#context) · [Digest](#digest) · [Draft](#draft) · [Edit](#edit) · [Handoff](#handoff) · [Observation](#observation) · [Prompt scope](#prompt-scope) · [Recipe](#recipe) · [Release](#release) · [Replay](#replay) · [Saved input](#saved-input) · [Scope](#scope) · [Snapshot](#snapshot) · [Step](#step) · [Workflow scope](#workflow-scope)

## Arm

One of the two runs of a comparison: `baseline` or `candidate`. With `compare=True` a report has both. Without it you get the candidate alone. In the launcher and the labs, the switch is `--compare`.

Seen in: the two blocks of [the report](../start/full-report.md#2-read-one-arm-field-by-field).

## Baseline

The run with the wording you have now, the [release](#release).

Seen in: the `baseline` rows of [First replay](../start/first-replay.md).

## Candidate

The run with your [edit](#edit). A single run, without a comparison, has this name too.

Seen in: the `candidate` rows of [First replay](../start/first-replay.md).

## Context

Everything the model receives in one call: the instruction, the question, documents and tool results.

Seen in: [Make your own edit](../start/make-your-own-edit.md#1-read-the-four-parts-of-the-app), where the part you change is a prefix.

## Digest

A fingerprint of some content. The same content always gives the same digest. It says nothing about the quality of an answer.

Seen in: the `revision` values of [the report](../start/full-report.md#2-read-one-arm-field-by-field).

## Draft

The new value you are trying, such as another instruction. The [release](#release) stays as it is.

Seen in: step 2 of [First replay](../start/first-replay.md#2-what-ran), where the draft is `Today: `.

## Edit

A new value for one field of one [step](#step). `Edit("answer", "prefix", "Today: ")` sets the field `prefix` of the step `answer`. It never changes the release.

Seen in: [Make your own edit](../start/make-your-own-edit.md).

## Handoff

What one step passes to the next. In the first replay, `research` hands the opening time to `answer`.

Seen in: [Every field of the report](../start/full-report.md#3-print-the-report-in-workflow-scope).

## Observation

A record of which calls ran, without their text. You cannot [replay](#replay) from it.

Seen in: [Record which calls ran](https://contextplay-ai.github.io/contextplay/docs/handbook/observe.html), and the [Go](../quickstarts/go.md) and [Java](../quickstarts/java.md) quickstarts.

## Prompt scope

One model call runs alone, on its [saved input](#saved-input). No other step and no tool runs.

Seen in: [Edit one call](../playbook/02-edit-one-call.md).

## Recipe

The entry of one step in the [release](#release), for example `{"prefix": "Visitor information: "}`. Your `render` function receives it, with your edit in it for the candidate.

Seen in: `RELEASE` in [first_replay.py](../start/first_replay.py).

## Release

The wording your app uses today, such as its instructions, with one entry per step. An experiment never changes it.

Seen in: `RELEASE` in every [quickstart](../quickstarts/README.md).

## Replay

Running one call, or the whole app, again with an [edit](#edit).

Seen in: [Edit one call](../playbook/02-edit-one-call.md) and [Run the whole app](../playbook/03-run-the-workflow.md).

## Saved input

What a step received before it called the model, kept so that you can replay the call later. In your own code it is a value or a file, and it has no time limit. The replay launcher writes its own file with `--save` and refuses it after one hour.

Seen in: [Save a call and replay it later](https://contextplay-ai.github.io/contextplay/docs/handbook/saved-inputs.html).

## Scope

How much of your app a replay runs: one call or everything. The Studio adds two more, described in [What next](what-next.md#the-studio).

Seen in: the `Scope` column of [First replay](../start/first-replay.md).

## Snapshot

The saved call or input that you pass to a replay in prompt scope, as in `snapshot=saved`.

Seen in: step 2 of [First replay](../start/first-replay.md#2-what-ran).

## Step

A place in your app that calls the model, under a name you choose. The first replay has two, `research` and `answer`. An agent with tools calls the model several times in one step.

Seen in: the `Steps` column of [First replay](../start/first-replay.md).

## Workflow scope

The whole app runs from the start, once per [arm](#arm). Its tools run again too.

Seen in: [Run the whole app](../playbook/03-run-the-workflow.md).

## Words of the launcher and the labs

These words belong to the [offline example files](../gallery/offline-files.md), the replay launcher and the [labs](../README.md#go-deeper-with-the-labs). You do not need them for the start pages, the quickstarts and the plays.

[Binding](#binding) · [Budget](#budget) · [Evidence](#evidence) · [Inference](#inference) · [Lesson](#lesson) · [Planner](#planner) · [Profile](#profile) · [Root](#root) · [Staged message](#staged-message) · [Trace](#trace) · [Track](#track) · [Writer](#writer) · [Field names by tool](#field-names-by-tool)

### Binding

The name a replay [profile](#profile) gives the one [step](#step) it lets you edit, such as `python/writer` or `langgraph/writer`. The step is the call. The binding is how the profile registers it. An [edit](#edit) targets exactly one binding, even when two bindings share a template.

Seen in: the `binding` field of the [LangGraph replay profile](https://github.com/contextplay-ai/contextplay-examples/blob/main/langgraph/standalone/replay.yaml).

### Budget

The maximum number of [inferences](#inference) that one experiment may make. A workflow comparison on the standalone chains needs a budget of four: two calls per arm.

Seen in: `max_inferences: 4` in the [LangGraph replay profile](https://github.com/contextplay-ai/contextplay-examples/blob/main/langgraph/standalone/replay.yaml), and the `budget` field of the launcher report.

### Evidence

What a run recorded to support a decision: which steps ran, request digests and call counts. `provider_evidence` reads `complete` when the provider events agree with the run, and `incomplete` when one was dropped, duplicated or carried the wrong run ID or request digest.

Seen in: the `provider_evidence` field of a lab report, and the last paragraph of the [startup checks](https://github.com/contextplay-ai/contextplay-examples/blob/main/STARTUP.md).

### Inference

One model call. The [planner](#planner) counts inferences against the [budget](#budget) before anything runs. The [root](#root) function is not an inference. On a standalone chain, prompt scope makes one inference per arm, `writer`, and workflow scope makes two, `extract` and `writer`.

Seen in: the `inferences` field of the replay launcher report, mapped in [Field names by tool](#field-names-by-tool).

### Lesson

One of the four example shapes in every [track](#track): `prompt` (one call), `chain` (two calls with a handoff), `tools` (a tool call) and `team` (several agents).

Seen in: the lesson table of the [examples README](https://github.com/contextplay-ai/contextplay-examples/blob/main/README.md#2-choose-a-framework).

### Planner

The Rust program `contextplay-plan`. It checks each experiment and authorizes the plan before any model call runs. The replay launcher finds it through `CONTEXTPLAY_PLANNER_EXECUTABLE`.

Seen in: [Experiment refused](troubleshooting.md#experiment-refused), which shows how to install it.

### Profile

A YAML file that registers a script for replay. It pins the script digest and package versions, names the binding, and sets the budget. The observation launcher uses a separate profile, `scripts/observe.yaml`, that lists which functions to observe.

Seen in: the [LangGraph replay profile](https://github.com/contextplay-ai/contextplay-examples/blob/main/langgraph/standalone/replay.yaml).

### Root

The entry function of a standalone chain, the one a workflow-scope replay starts from. It is not a model call. It calls `extract`, then the [writer](#writer). The replay profile names it in its `root` field, for example `root: run`.

Seen in: the trace of a workflow replay in [Replay a reviewed app with the launcher](https://contextplay-ai.github.io/contextplay/docs/handbook/replay-launcher.html).

### Staged message

A preview of an outgoing message kept in memory. Nothing is sent. Lab reports count them in `messages_staged`.

Seen in: the lesson table in the [examples README](https://github.com/contextplay-ai/contextplay-examples/blob/main/README.md#3-compare-two-ways-to-run-the-same-draft), where only the `team` lesson in workflow scope stages one message.

### Trace

The list of steps one arm ran, in order, as the replay launcher reports it in `arms.<arm>.trace`. Prompt scope shows `writer`. Workflow scope shows `root`, `extract`, `writer`.

Seen in: [Field names by tool](#field-names-by-tool).

### Track

One framework folder in the examples repository: `python`, `langgraph`, `langchain`, `deepagents`, `adk` or `crewai`. Each track holds the same four [lessons](#lesson).

Seen in: the track table of the [examples README](https://github.com/contextplay-ai/contextplay-examples/blob/main/README.md#2-choose-a-framework).

### Writer

The second model call of a standalone chain, and the one its replay profile lets you edit. It receives the handoff from `extract`. In each chain the function is named `write`, and the profile registers it as `writer`, so reports and traces show `writer`.

Seen in: `writer: write` and `binding: python/writer` in the [Plain Python replay profile](https://github.com/contextplay-ai/contextplay-examples/blob/main/python/standalone/replay.yaml).

### Field names by tool

`tutorial.py`, the museum lab and the replay launcher print the same ideas under different names. The museum lab is the comparison runner used by the [framework labs](../README.md#2-follow-a-framework-lab). The [replay launcher](https://contextplay-ai.github.io/contextplay/docs/handbook/replay-launcher.html) runs a small offline script that a colleague approved.

| Field | `tutorial.py` | Museum lab | Replay launcher |
| --- | --- | --- | --- |
| Scope | Named by `prompt_steps` and `workflow_steps` | `scope` | `scope` |
| Steps | `prompt_steps`, `workflow_steps` | `arms.<arm>.steps` | `arms.<arm>.trace` |
| Answer | `arms.<arm>.answer` | `arms.<arm>.answer` | `arms.<arm>.result` |
| Request digest | `arms.<arm>.request_sha256` | `arms.<arm>.answer_request` | `arms.<arm>.writer_request_sha256` |
| Release | `release` | `release` | `release` |

The museum lab report is built in [lab/experiment.py](https://github.com/contextplay-ai/contextplay-examples/blob/main/lab/experiment.py) in the examples repository. The replay launcher is [scripts/replay.py](https://github.com/contextplay-ai/contextplay-examples/blob/main/scripts/replay.py) in the same repository. Its `trace` lists the steps of a standalone chain: `root` is the entry function, not a model call, and `extract` and `writer` are the two model calls. See [trace](#trace) and [root](#root).

The wording you edit also has three spellings.

| Setting | Tutorial `config.yaml` | Lab track `config.yaml` | Launcher `replay.yaml` |
| --- | --- | --- | --- |
| Released wording | `release_prefix` | `prefix` | `base` |
| Draft wording | `draft_prefix` | `draft` | `draft` |

Each tool adds a few fields of its own. The lab adds `catalog_reads`, `messages_staged` and `provider_evidence`, which is `complete` or `incomplete`. The launcher adds `inferences`, the model calls each arm made, `budget` and `target`, which is `visited` or `skipped`. See [evidence](#evidence) and [budget](#budget).

## Next

[Troubleshooting](troubleshooting.md) · [FAQ](faq.md) · [What next](what-next.md)
