# Change the input, keep the edit

**Beginner** · 5 minutes · Python 3.11 or later, an Anthropic key · needs network

So far you asked one question: "When does Orbit open?" Visitors ask others. Does the edit help there too?

Keep the edit and change the question.

You need the folder and `desk.py` from [Set up once](README.md#set-up-once). This play makes twelve model calls: three questions, two versions, two calls each.

## 1. Save this as `change_the_input.py`

```python
from contextplay import Edit
from desk import RELEASE, experiment

QUESTIONS = [
    "When does Orbit open?",
    "When can I have lunch?",
    "When does Orbit open tomorrow?",
]

current = RELEASE["answer"]["instruction"]
edit = Edit("answer", "instruction", current + " Say 'today' next to the time.")
for question in QUESTIONS:
    runs = experiment.run("workflow", edit, entry=question, compare=True)
    print(question)
    for arm, run in runs.items():
        print(f"  {arm:10} {run['result']}")
```

## 2. Run it

```sh
.venv/bin/python change_the_input.py
```

```text
When does Orbit open?
  baseline   Welcome! Orbit opens at 10:30 in Hall B.
  candidate  Welcome! Orbit opens today at 10:30 in Hall B.
When can I have lunch?
  baseline   Welcome! The cafe in Hall A serves lunch from 12:00.
  candidate  Welcome! The cafe in Hall A serves lunch today from 12:00.
When does Orbit open tomorrow?
  baseline   Welcome! Orbit opens at 10:30 in Hall B.
  candidate  Welcome! Orbit opens today at 10:30 in Hall B.
```

These lines come from a scripted test model, so your wording will differ.

## 3. Read every pair

The first two pairs are what you wanted. Now read the last one. The visitor asked about tomorrow, and `candidate` says today. `baseline` did not make this mistake. Your edit did.

A live model may notice the mismatch and write something better. The sentence is still wrong, because it asks for "today" whatever the visitor wants to know.

One question could not show you this. When you test your own edit, ask at least these three:

| Question | What it tells you |
| --- | --- |
| One the edit is meant for | Whether it does its job |
| One on another subject | Whether other replies stay right |
| One where the new words could be wrong | Whether it does harm |

## Next

- [Play 5: Decide](05-decide.md) repairs the edit.
- [Playbook](README.md)
