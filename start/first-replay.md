# Zero to first replay in 10 minutes

**Beginner** · 10 minutes · Git, Python 3.11+ · offline after install

A visitor asks when Orbit opens. The research step finds the time. The answer step starts with "Visitor information:". You want it to start with "Today:". Can you try that wording on the answer step alone, then on the whole workflow?

Everything on this page runs on your machine with synthetic data. No server, account or model key. Only the clone and the install use the network.

You need Git and Python 3.11 or later. [Before you begin](before-you-begin.md) checks both.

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

**Limit.** This check shows that the answer step received the same request in both scopes. It says nothing about model quality.

## If something went wrong

- `command not found` for `git` or `python3`: see [Command not found](../reference/troubleshooting.md#command-not-found).
- `No matching distribution found for contextplay==0.1.0`: your Python is older than 3.11. See [Python too old for the SDK](../reference/troubleshooting.md#python-too-old-for-the-sdk).
- `ensurepip is not available` or `No module named pip`: see [Virtual environment has no pip](../reference/troubleshooting.md#virtual-environment-has-no-pip).
- `No module named 'contextplay'`: run with `.venv-start/bin/python`. See [SDK not in this interpreter](../reference/troubleshooting.md#sdk-not-in-this-interpreter).

## Next

- [Make your own edit](make-your-own-edit.md)
- [Pick your framework](../quickstarts/README.md)
