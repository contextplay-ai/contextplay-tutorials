# Zero to first replay in 10 minutes

**Beginner** · 10 minutes · Git, Python 3.11+ · offline after install

A visitor asks when Orbit opens. The research step finds the time. The answer step starts with "Visitor information:". You want it to start with "Today:". Can you try that wording on the answer step alone, then on the whole workflow?

Everything on this page runs on your machine with synthetic data. No server, account or model key. Only the clone and the install use the network.

## What you will see

| Check | Expected result |
| --- | --- |
| Baseline answer | Visitor information: Orbit opens at 10:30 in Hall B. |
| Candidate answer | Today: Orbit opens at 10:30 in Hall B. |
| Prompt scope steps | `answer` |
| Workflow scope steps | `research, answer` |
| Answer request across scopes | Matches |

## Before you begin

You need two tools. Check them in [Before you begin](before-you-begin.md#install-check).

- Git, to clone this tutorials repository.
- Python 3.11 or newer. The SDK comes from PyPI in step 1.

This page needs no Rust, uv, Node.js or core checkout. Rust comes in at the quickstarts, where replaying a framework example needs the [planner](../reference/glossary.md#planner). The [version table](before-you-begin.md#versions) links every installer.

## 1. Install and run

Clone this repository from the directory that should hold it.

```sh
git clone https://github.com/contextplay-ai/contextplay-tutorials.git
cd contextplay-tutorials
```

Run these three commands from the root of the tutorials checkout. The second one downloads the SDK.

```sh
python3 -m venv .venv-start
.venv-start/bin/python -m pip install contextplay==0.1.0
.venv-start/bin/python start/first_replay.py
```

```text
Scope     Arm        Steps             Answer
prompt    baseline   answer            Visitor information: Orbit opens at 10:30 in Hall B.
prompt    candidate  answer            Today: Orbit opens at 10:30 in Hall B.
workflow  baseline   research, answer  Visitor information: Orbit opens at 10:30 in Hall B.
workflow  candidate  research, answer  Today: Orbit opens at 10:30 in Hall B.

Answer request matches across scopes: yes
Release unchanged: yes
```

## 2. What ran?

Open [first_replay.py](first_replay.py). The [release](../reference/glossary.md#release) holds the approved prefix for each step. A stand-in model adds the prefix to its input, so the effect of the [edit](../reference/glossary.md#edit) shows in the answer. The script makes one edit and runs it twice.

```python
edit = Edit("answer", "prefix", "Today: ")
prompt = experiment.run(
    "prompt", edit, snapshot={"step": "answer", "inputs": CATALOG["Orbit"]}, compare=True,
)
full = experiment.run("workflow", edit, entry="Orbit", compare=True)
```

- In [prompt scope](../reference/glossary.md#prompt-scope) only the answer [step](../reference/glossary.md#step) runs. `snapshot=` supplies its input, a [snapshot](../reference/glossary.md#snapshot) of the fact. Research does not run.
- In [workflow scope](../reference/glossary.md#workflow-scope) `entry=` names the exhibit the workflow starts from. Research runs first and hands its fact to the answer step.
- `compare=True` adds the [baseline](../reference/glossary.md#baseline) arm, which uses the release. The [candidate](../reference/glossary.md#candidate) arm uses the [draft](../reference/glossary.md#draft).

The last two lines are checks. The request is everything the answer step received: its prefix and its text. It was the same in both scopes, and the release did not change.

**Limit.** A matching [digest](../reference/glossary.md#digest) shows the answer step received the same request in both scopes. It says nothing about model quality.

## 3. Run the tutorial unchanged

The tutorial uses the same story and adds a saved input. Run both orders from the same directory.

```sh
.venv-start/bin/python tutorial.py
.venv-start/bin/python tutorial.py --workflow-first
```

| Check | Expected result |
| --- | --- |
| Baseline answer | Visitor information: Orbit opens at 10:30 in Hall B. |
| Candidate answer | Today: Orbit opens at 10:30 in Hall B. |
| Prompt steps | `answer` |
| Workflow steps | `research`, then `answer` |
| Baseline request | Matches between prompt and workflow scopes |
| Edited request | Matches between explicit input, workflow handoff, and saved input replay |
| Changed saved input | Rejected before inference |

Both orders print the same report. The last line, **rejected before inference**, means a [saved input](../reference/glossary.md#saved-input) changed after capture is refused before any model call, or [inference](../reference/glossary.md#inference), runs.

## What did this not need?

Nothing was observed. The script supplied its own inputs and the calls could be rebuilt from the release. [Observation](../reference/glossary.md#observation) records metadata. [Replay](../reference/glossary.md#replay) needs an approved input and a call it can reconstruct.

![Observation runs the app as it is and records only metadata. Replay needs an approved input and a reconstructable call before it runs the edited call and returns a baseline and a candidate.](../brand/observe-vs-replay.svg)

## If something went wrong

- `command not found` for `git` or `python3`: see [Command not found](../reference/troubleshooting.md#command-not-found).
- `No matching distribution found for contextplay==0.1.0`: your Python is older than 3.11. See [Python too old for the SDK](../reference/troubleshooting.md#python-too-old-for-the-sdk).
- `ensurepip is not available` or `No module named pip`: see [Virtual environment has no pip](../reference/troubleshooting.md#virtual-environment-has-no-pip).
- `No module named 'contextplay'`: run with `.venv-start/bin/python`. See [SDK not in this interpreter](../reference/troubleshooting.md#sdk-not-in-this-interpreter).

## Next

- [Read the report](read-the-report.md)
- [Make your own edit](make-your-own-edit.md)
- [Pick your framework](../quickstarts/README.md)
