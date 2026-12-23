# Decide: keep, revise or drop

**Beginner** · 10 minutes · Python 3.11 or later, an Anthropic key · needs network

"Say 'today' next to the time" is right for two questions and wrong for the third. What do you do with it?

You have three choices:

| Choice | When | What you do |
| --- | --- | --- |
| **Keep** | Every reply is as good as before, or better | Copy the sentence into your instructions |
| **Revise** | The idea is right, the wording is not | Change the edit and ask the same questions again |
| **Drop** | The change helps nobody, or belongs in another call | Write down why, so nobody tries it twice |

Visitors do want to know the day. The wording is the problem, so revise it.

You need the folder and `desk.py` from [Set up once](README.md#set-up-once). This play makes twelve model calls.

## 1. Save this as `decide.py`

```python
from pathlib import Path

from contextplay import Edit
from desk import RELEASE, experiment

QUESTIONS = [
    "When does Orbit open?",
    "When can I have lunch?",
    "When does Orbit open tomorrow?",
]
SENTENCE = "Name the day the visitor asks about. If they name none, say 'today'."

current = RELEASE["answer"]["instruction"]
edit = Edit("answer", "instruction", f"{current} {SENTENCE}")

record = f"# Decision\n\nStep: {edit.step}\nAdded: {SENTENCE}\n"
for question in QUESTIONS:
    runs = experiment.run("workflow", edit, entry=question, compare=True)
    record += f"\n{question}\n"
    record += f"- before: {runs['baseline']['result']}\n"
    record += f"- after: {runs['candidate']['result']}\n"
record += "\nDecision:\nReason:\n"

Path("decision.md").write_text(record)
print(record)
```

The new sentence covers the question that failed. The questions are the same as in play 4, so you can see whether the repair broke anything. The program also saves what it prints in a file, `decision.md`.

## 2. Run it

```sh
.venv/bin/python decide.py
```

```text
# Decision

Step: answer
Added: Name the day the visitor asks about. If they name none, say 'today'.

When does Orbit open?
- before: Welcome! Orbit opens at 10:30 in Hall B.
- after: Welcome! Orbit opens today at 10:30 in Hall B.

When can I have lunch?
- before: Welcome! The cafe in Hall A serves lunch from 12:00.
- after: Welcome! The cafe in Hall A serves lunch today from 12:00.

When does Orbit open tomorrow?
- before: Welcome! Orbit opens at 10:30 in Hall B.
- after: Welcome! Orbit opens tomorrow at 10:30 in Hall B.

Decision:
Reason:
```

These lines come from a scripted test model, so your wording will differ.

**Limit.** Three questions, asked once, are a start and not a proof. For a change that matters, add questions to `QUESTIONS` before you decide. List an important one twice, because a live model can answer it differently each time. Not happy yet? Change `SENTENCE`. Each run writes `decision.md` anew.

## 3. Write the decision down

Every reply now names the right day. Open `decision.md` and fill in its last two lines:

```text
Decision: keep
Reason: All three replies name the right day. The times and halls did not change.
```

Then give the file a name of its own, such as `decision-day.md`, so that the next run does not replace it. It tells the next person what changed, what you asked and why you said yes. A dropped edit deserves the same two lines.

## 4. Keep the edit

ContextPlay never changes your files, so you copy the sentence into `desk.py` yourself:

~~~python
    "answer": {
        "instruction": "Greet the visitor. Then answer from the notes in one sentence. "
        "Name the day the visitor asks about. If they name none, say 'today'."
    },
~~~

This text is now the baseline for your next edit.

## Next

- [Play 6: Take it to Studio](06-studio.md)
- [Use the plays on your own app](README.md#use-the-plays-on-your-own-app)
- [Playbook](README.md)
