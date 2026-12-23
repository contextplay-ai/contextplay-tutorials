<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../brand/lockup-reverse.svg">
    <img src="../brand/lockup.svg" width="248" alt="ContextPlay">
  </picture>
</p>

# Playbook

[Start here](../start/README.md) · [Quickstarts](../quickstarts/README.md) · [Playbook](README.md) · [Glossary](../reference/glossary.md)

Your museum help desk app tells a visitor, "Orbit opens at 10:30 in Hall B." The visitor writes back, "Is that today?" You want replies to say "today", so you add a sentence to an instruction and try it on one question. It looks right. Do you keep it?

These six plays take that one edit from the first look to a decision. The app is a small Python program that calls Claude. On the way, the edit gives a visitor a wrong answer, and you repair it.

![Plays 1 to 5: find the call, edit one call, run the whole app, then decide. Revise loops back to the edit. Keep or drop ends in a written record. Play 6 shows the same loop in a browser.](../brand/playbook-loop.svg)

## The six plays

| Play | What you do | You finish with |
| ---: | --- | --- |
| 1 | [Find the call that writes the words](01-find-the-call.md) | The step to edit |
| 2 | [Try the edit on one call](02-edit-one-call.md) | The old and the new reply, side by side |
| 3 | [Run the whole app](03-run-the-workflow.md) | The new reply as the visitor gets it |
| 4 | [Change the input, keep the edit](04-change-the-input.md) | The question where the edit goes wrong |
| 5 | [Decide: keep, revise or drop](05-decide.md) | A better edit and a written record |
| 6 | [Take it to Studio](06-studio.md) | The same steps in a browser, on a sample app |

Plays 1 to 5 take about 30 minutes and make 34 short model calls, billed to your own key. Play 6 takes 15 minutes and needs no key. Do the plays in order the first time. Later, [use the plays on your own app](#use-the-plays-on-your-own-app).

## Set up once

You need Python 3.11 or later and an Anthropic key. Run these lines in the folder where you keep your projects, with your key in the last one.

```sh
mkdir museum
cd museum
python3 -m venv .venv
.venv/bin/python -m pip install contextplay==0.1.0 anthropic==2.25.0
export ANTHROPIC_API_KEY="paste-your-key-here"
```

If you did the [Plain Python quickstart](../quickstarts/python.md), keep its folder and terminal instead. [Choose a model and set up your key](https://contextplay-ai.github.io/contextplay/docs/handbook/example-real-models.html) covers other models, cost and data retention.

Save this as `desk.py`. It is the help desk app, and plays 1 to 5 import it.

```python
import os

import anthropic

from contextplay import Experiment

client = anthropic.Anthropic()
MODEL = os.environ.get("MODEL", "claude-opus-5-6")

GUIDE = (
    "The museum opens at 10:00 and closes at 17:00. Orbit opens at 10:30 in Hall B. "
    "The cafe in Hall A serves lunch from 12:00."
)

RELEASE = {
    "find": {"instruction": "Look up the time and the hall. Use one sentence."},
    "answer": {"instruction": "Greet the visitor. Then answer from the notes in one sentence."},
}


def render(step, recipe, inputs):
    return {
        "system": recipe["instruction"],
        "messages": [{"role": "user", "content": inputs}],
    }


def infer(step, request):
    reply = client.messages.create(model=MODEL, max_tokens=16000, **request)
    return "".join(block.text for block in reply.content if block.type == "text")


def workflow(question, invoke):
    fact = invoke("find", f"Guide: {GUIDE}\nQuestion: {question}")
    return invoke("answer", f"Question: {question}\nNotes: {fact}")


experiment = Experiment(RELEASE, render, infer, workflow)
```

The app answers in two model calls. `find` looks up a fact in the guide, and `answer` turns it into a reply.

- `RELEASE` holds the instruction of each call. This is the text you may edit.
- `render` builds a request from an instruction and an input, and `infer` sends it to Claude.
- `workflow` makes the two calls. Each one goes through `invoke`, so ContextPlay can save it and run it again.

`desk.py` calls no model by itself. Go on with [play 1](01-find-the-call.md).

## Use the plays on your own app

1. Write your own `desk.py`. [Use ContextPlay in your own app](https://contextplay-ai.github.io/contextplay/docs/handbook/your-own-app.html) shows how.
2. If your app sends mail or charges a card, swap in a test version of that tool first. Every play runs the whole app, plays 4 and 5 six times each. [Replay a whole workflow](https://contextplay-ai.github.io/contextplay/docs/handbook/replay-workflow.html) shows how.
3. In the play files, change the questions, the step name and the sentence. In play 2, `saved` must be a call of that step. As written, it is the last call.
4. If some questions skip that step, print `visited` in plays 4 and 5 too, as in play 3. Where it says `False`, your edit was not tested.

## License

[Apache License 2.0](../LICENSE) · [Notices](../NOTICE)
