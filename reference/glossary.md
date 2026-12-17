# Glossary

**Reference** · 30 terms · read as needed

Every program page uses these words with these meanings. Each entry gives a short definition and one place where you can see the term in use.

[Arm](#arm) · [Baseline](#baseline) · [Binding](#binding) · [Budget](#budget) · [Candidate](#candidate) · [Context](#context) · [Digest](#digest) · [Draft](#draft) · [Edit](#edit) · [Evidence](#evidence) · [Handoff](#handoff) · [Inference](#inference) · [Lesson](#lesson) · [Observation](#observation) · [Planner](#planner) · [Profile](#profile) · [Prompt scope](#prompt-scope) · [Recipe](#recipe) · [Release](#release) · [Replay](#replay) · [Root](#root) · [Saved input](#saved-input) · [Scope](#scope) · [Snapshot](#snapshot) · [Staged message](#staged-message) · [Step](#step) · [Trace](#trace) · [Track](#track) · [Workflow scope](#workflow-scope) · [Writer](#writer)

## Arm

One side of a comparison. A run with `--compare` has two arms, `baseline` and `candidate`. Without `--compare` you get the candidate alone.

Seen in: the `arms` object of every report, explained in [The four fields](../start/read-the-report.md#the-four-fields).

## Baseline

The arm that uses the [release](#release), the context currently in use. It shows what the call answers without your edit.

Seen in: the expected-result table of the [tutorials README](../README.md), where the baseline answer is **Visitor information: Orbit opens at 10:30 in Hall B.**

## Binding

The name a replay [profile](#profile) gives the one [step](#step) it lets you edit, such as `python/writer` or `langgraph/writer`. The step is the call. The binding is how the profile registers it. An [edit](#edit) targets exactly one binding, even when two bindings share a template.

Seen in: the `binding` field of the [LangGraph replay profile](https://github.com/contextplay-ai/contextplay-examples/blob/main/langgraph/standalone/replay.yaml).

## Budget

The maximum number of [inferences](#inference) that one experiment may make. A workflow comparison on the standalone chains needs a budget of four: two calls per arm.

Seen in: `max_inferences: 4` in the [LangGraph replay profile](https://github.com/contextplay-ai/contextplay-examples/blob/main/langgraph/standalone/replay.yaml), and the `budget` field of the launcher report.

## Candidate

The arm that uses the [draft](#draft). It shows what the call answers with your edit.

Seen in: the [tutorials README](../README.md), where the candidate answer is **Today: Orbit opens at 10:30 in Hall B.**

## Context

The text a model call receives: user prompt, system prompt, instructions, history, retrieved content and tool results. ContextPlay changes context without changing application code.

Seen in: the core README section [What changed the answer?](https://github.com/contextplay-ai/contextplay/blob/main/README.md#what-changed-the-answer)

## Digest

A SHA-256 fingerprint of a request or a release. Equal digests mean the same request. A digest says nothing about answer quality.

Seen in: `release`, `request_sha256`, `answer_request` and `writer_request_sha256`, mapped in [Field names by tool](../start/read-the-report.md#field-names-by-tool).

## Draft

The edited value you are trying. It stays separate from the release until someone approves it.

Seen in: `draft_prefix` in the tutorials [config.yaml](../config.yaml), and `draft: Close the survey gate` in the [LangGraph replay profile](https://github.com/contextplay-ai/contextplay-examples/blob/main/langgraph/standalone/replay.yaml).

## Edit

One change to one field of one [step](#step). In the Python SDK, `Edit("answer", "prefix", "Today: ")` replaces the `prefix` field of the `answer` step. The replay launcher names the edited step by its [binding](#binding).

Seen in: [ContextPlay for Python](https://github.com/contextplay-ai/contextplay/blob/main/sdk/python/README.md#compare-one-prompt-locally).

## Evidence

What a run recorded to support a decision: which steps ran, request digests and call counts. `provider_evidence` reads `complete` when the provider events agree with the run, and `incomplete` when one was dropped, duplicated or carried the wrong run ID or request digest.

Seen in: the `provider_evidence` field of a lab report, and the last paragraph of the [startup checks](https://github.com/contextplay-ai/contextplay-examples/blob/main/STARTUP.md).

## Handoff

The value one step passes to the next, such as the tide time that `extract` gives the writer. Workflow scope produces a handoff; prompt scope takes it as input.

Seen in: the saved-handoff steps of [Replay a registered edit](https://github.com/contextplay-ai/contextplay-examples/blob/main/replay-checkout.md).

## Inference

One model call. The [planner](#planner) counts inferences against the [budget](#budget) before anything runs. The [root](#root) function is not an inference. On a standalone chain, prompt scope makes one inference per arm, `writer`, and workflow scope makes two, `extract` and `writer`.

Seen in: the `inferences` field of the replay launcher report, mapped in [Field names by tool](../start/read-the-report.md#field-names-by-tool).

## Lesson

One of the four example shapes in every [track](#track): `prompt` (one call), `chain` (two calls with a handoff), `tools` (a tool call) and `team` (several agents).

Seen in: the lesson table of the [examples README](https://github.com/contextplay-ai/contextplay-examples/blob/main/README.md#2-choose-a-framework).

## Observation

Recording metadata about calls: which graph, agent, model and tool entries ran. Observation keeps no prompt text, tool results or responses, so it never enables [replay](#replay) on its own.

Seen in: the summary line that `scripts/observe.py` prints in the [LangGraph quickstart](../quickstarts/langgraph.md), such as `graph=1, model=2`.

## Planner

The Rust program `contextplay-plan`. It checks each experiment and authorizes the plan before any model call runs. The replay launcher finds it through `CONTEXTPLAY_PLANNER_EXECUTABLE`.

Seen in: [Experiment refused](troubleshooting.md#experiment-refused), which shows how to install it.

## Profile

A YAML file that registers a script for replay. It pins the script digest and package versions, names the binding, and sets the budget. The observation launcher uses a separate profile, `scripts/observe.yaml`, that lists which functions to observe.

Seen in: the [LangGraph replay profile](https://github.com/contextplay-ai/contextplay-examples/blob/main/langgraph/standalone/replay.yaml).

## Prompt scope

Replay of one selected call with a supplied or saved input. Nothing upstream runs, so each arm makes one call. Also called prompt replay.

Seen in: the trace `writer` in the [LangGraph quickstart](../quickstarts/langgraph.md). See also [Scope](#scope).

## Recipe

The stored template for one [step](#step), for example `{"prefix": "Visitor information: "}` for the answer step. An arm renders its request from the recipe and the inputs, so an edit changes the recipe, not the code.

Seen in: `RELEASE` in [first_replay.py](../start/first_replay.py), the first argument of `Experiment`.

## Release

The approved context currently in use. Its digest, the `release` field, stays fixed for the whole experiment. Approving a draft and making it the release is a separate, reviewed step.

Seen in: the `release` field explained in [The four fields](../start/read-the-report.md#the-four-fields).

## Replay

Running a call or a workflow again with the edit applied, usually beside the unedited baseline. Replay needs approved inputs and a way to reconstruct the call. Observation alone is not enough.

Seen in: `scripts/replay.py` in [Replay a registered edit](https://github.com/contextplay-ai/contextplay-examples/blob/main/replay-checkout.md).

## Root

The entry function of a standalone chain, the one a workflow-scope replay starts from. It is not a model call. It calls `extract`, then the [writer](#writer). The replay profile names it in its `root` field, for example `root: run`.

Seen in: the trace `root`, `extract`, `writer` in the [Plain Python quickstart](../quickstarts/python.md).

## Saved input

A recorded input to a call that can be checked and reused. The launcher saves it with `--save`, loads it with `--saved` and checks it against a separate SHA-256 receipt passed with `--sha256`. A saved input expires after one hour.

Seen in: [Change the input, keep the edit](../playbook/04-change-the-input.md).

## Scope

How much of the workflow executes in a replay. Beginner pages use [prompt scope](#prompt-scope) and [workflow scope](#workflow-scope). The Studio adds two more, described in [What next](what-next.md#the-studio).

Seen in: the `scope` field of the lab and launcher reports, and the steps each arm ran in [First replay](../start/first-replay.md).

## Snapshot

The Python SDK name for a [saved input](#saved-input) passed to `Experiment.run`, for example `snapshot={"step": "answer", "inputs": "Orbit opens at 10:30 in Hall B."}`.

Seen in: step 2 of [First replay](../start/first-replay.md#2-what-ran).

## Staged message

A preview of an outgoing message kept in memory. Nothing is sent. Lab reports count them in `messages_staged`.

Seen in: the lesson table in the [examples README](https://github.com/contextplay-ai/contextplay-examples/blob/main/README.md#3-compare-two-ways-to-run-the-same-draft), where only the `team` lesson in workflow scope stages one message.

## Step

One named call in a workflow, usually a model call. An [edit](#edit) changes one field of one step. The first replay has two steps, `research` and `answer`. Each standalone chain has `extract` and `writer`, started by the [root](#root) function. Pages also say call, node or agent when the framework uses that word.

Seen in: the `Steps` column of [First replay](../start/first-replay.md).

## Trace

The list of steps one arm ran, in order, as the replay launcher reports it in `arms.<arm>.trace`. Prompt scope shows `writer`. Workflow scope shows `root`, `extract`, `writer`.

Seen in: [Field names by tool](../start/read-the-report.md#field-names-by-tool).

## Track

One framework folder in the examples repository: `python`, `langgraph`, `langchain`, `deepagents`, `adk` or `crewai`. Each track holds the same four [lessons](#lesson).

Seen in: the track table of the [examples README](https://github.com/contextplay-ai/contextplay-examples/blob/main/README.md#2-choose-a-framework).

## Workflow scope

Replay that starts at the workflow entry, so upstream steps run first and produce the handoff. Also called full workflow replay.

Seen in: the trace `root`, `extract`, `writer` in the [LangGraph quickstart](../quickstarts/langgraph.md). See also [Scope](#scope).

## Writer

The second model call of a standalone chain, and the one its replay profile lets you edit. It receives the handoff from `extract`. In each chain the function is named `write`, and the profile registers it as `writer`, so reports and traces show `writer`.

Seen in: `writer: write` and `binding: python/writer` in the [Plain Python replay profile](https://github.com/contextplay-ai/contextplay-examples/blob/main/python/standalone/replay.yaml).

## Next

[Troubleshooting](troubleshooting.md) · [FAQ](faq.md) · [What next](what-next.md)
