# Run the whole app

**Beginner** · 5 minutes · Python 3.11 or later, an Anthropic key · needs network

The edit looks right on one call. But a visitor never sees one call. They see what the whole app returns. Does the new wording arrive there?

Run every step twice, once with the current instruction and once with yours. This is called [workflow scope](../reference/glossary.md#workflow-scope).

You need the folder and `desk.py` from [Set up once](README.md#set-up-once). This play makes four model calls, two per version.

## 1. Save this as `run_the_workflow.py`

```python
from contextplay import Edit
from desk import RELEASE, experiment

current = RELEASE["answer"]["instruction"]
edit = Edit("answer", "instruction", current + " Say 'today' next to the time.")
runs = experiment.run("workflow", edit, entry="When does Orbit open?", compare=True)
for arm, run in runs.items():
    print(arm)
    print("  steps  ", " > ".join(call["step"] for call in run["calls"]))
    print("  visited", run["visited"])
    print("  result ", run["result"])
```

The edit is the same as in play 2. This time you pass no saved call. ContextPlay hands the question in `entry` to your whole app, once per version.

## 2. Run it

```sh
.venv/bin/python run_the_workflow.py
```

```text
baseline
  steps   find > answer
  visited True
  result  Welcome! Orbit opens at 10:30 in Hall B.
candidate
  steps   find > answer
  visited True
  result  Welcome! Orbit opens today at 10:30 in Hall B.
```

These lines come from a scripted test model, so your wording will differ.

## 3. Read it from top to bottom

- **`steps`**: both versions made the same two calls, in the same order.
- **`visited`**: `True` means the run used the step you edited. If it says `False`, the two results tell you nothing about your edit.
- **`result`**: this is the reply the visitor gets. The new wording arrived.

`find` ran again for each version. A live model may write its note a little differently each time, and that can change the reply too. This is why you tried the call alone first.

## Next

- [Play 4: Change the input, keep the edit](04-change-the-input.md)
- [Playbook](README.md)
