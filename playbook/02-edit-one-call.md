# Try the edit on one call

**Beginner** · 5 minutes · Python 3.11 or later, an Anthropic key · needs network

In play 1 you found the call that writes the reply. Now you add one sentence to its instruction: "Say 'today' next to the time." What does the reply say then?

Run that call again with the old and the new instruction, on the same saved input. This is called [prompt scope](../reference/glossary.md#prompt-scope).

You need the folder and `desk.py` from [Set up once](README.md#set-up-once). This play makes four model calls: two to get a saved call and two to compare.

## 1. Save this as `edit_one_call.py`

```python
from contextplay import Edit
from desk import RELEASE, experiment

first = experiment.run("workflow", entry="When does Orbit open?")["candidate"]
saved = first["calls"][-1]

current = RELEASE["answer"]["instruction"]
edit = Edit("answer", "instruction", current + " Say 'today' next to the time.")
for arm, run in experiment.run("prompt", edit, snapshot=saved, compare=True).items():
    print(f"{arm:10} {run['result']}")
```

- `saved` is the last call of the run, the one you picked in play 1.
- `Edit` names the step, the field and the new text: the current instruction plus your sentence.
- `compare=True` runs the call twice. `baseline` uses the current instruction and `candidate` uses yours.

## 2. Run it

```sh
.venv/bin/python edit_one_call.py
```

```text
baseline   Welcome! Orbit opens at 10:30 in Hall B.
candidate  Welcome! Orbit opens today at 10:30 in Hall B.
```

These lines come from a scripted test model, so your wording will differ. **Check** that `candidate` says "today".

## 3. Read the two lines

Both calls got the same input: the visitor's question and the note that `find` wrote. The instruction is the only difference between the two requests. So this is a fair first look at your sentence, and it costs one call per version.

**Limit.** A live model can word the same answer differently each time. Run the file again before you trust a small difference.

## 4. Try your own wording

Change the sentence in the `edit` line and run the file again, until you like a reply. The files of the next plays have their own copy of the sentence, so you can leave yours as it is.

## Next

- [Play 3: Run the whole app](03-run-the-workflow.md)
- [Playbook](README.md)
