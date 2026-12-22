# Make your own edit

**Beginner** · 5 minutes · Python 3.11+ · offline

The first replay tried "Today:" for you. Now the museum asks about "Welcome:". Which lines of the app hold the wording, and how do you try another one without rewriting them?

Everything on this page runs on your machine with synthetic data. No server, account or model key.

## What you will see

| Check | Expected result |
| --- | --- |
| Unchanged answer | Visitor information: Orbit opens at 10:30 in Hall B. |
| Candidate with your wording | Welcome: Orbit opens at 10:30 in Hall B. |
| Edit on a field the release does not have | `ValueError: unknown step or field` |

## 1. Read the four parts of the app

Open [first_replay.py](first_replay.py). These lines are the whole app.

```python
RELEASE = {"research": {"prefix": ""}, "answer": {"prefix": "Visitor information: "}}
CATALOG = {"Orbit": "Orbit opens at 10:30 in Hall B."}


def render(step, recipe, text):
    """Build the request a model call would receive."""
    return {"prefix": recipe["prefix"], "text": text}


def infer(step, request):
    """Stand in for a model. Research reads the catalog. Answer adds the prefix."""
    if step == "research":
        return CATALOG[request["text"]]
    return request["prefix"] + request["text"]


def workflow(entry, invoke):
    """Research the exhibit, then hand the fact to the answer step."""
    fact = invoke("research", entry)
    return invoke("answer", fact)
```

The app makes two model calls, one after the other. Each call is a step with a name: `research`, then `answer`.

| Part | What it is | In this app |
| --- | --- | --- |
| `RELEASE` | The approved wording, one [recipe](../reference/glossary.md#recipe) per step. This wording is the [context](../reference/glossary.md#context) you can change | `answer` has the prefix `Visitor information: `. `research` has an empty prefix |
| `render` | Builds the request: everything one model call receives | The step's `prefix`, plus the input `text` |
| `infer` | Makes the model call | A stand-in model. For `research` it reads the catalog. For `answer` it puts the prefix in front of the text |
| `workflow` | The app itself: which steps run, in which order | `research` runs first. Its return value is the input to `answer` |

The stand-in model is not a real model. It is a plain function that returns the same text for the same request. That keeps the page offline and makes the effect of an edit visible in the answer.

Two more lines are ContextPlay.

```python
experiment = Experiment(RELEASE, render, infer, workflow)
edit = Edit("answer", "prefix", "Today: ")
```

`Experiment` takes the four parts. `Edit("answer", "prefix", "Today: ")` reads as: on the step `answer`, set the field `prefix` to `Today: `. The edit is a value in memory. It does not rewrite `RELEASE`.

## 2. Run the app unchanged

[first_report.py](first_report.py) imports the same four parts. The words you type after the file name choose the run.

| You type | What the file calls | Meaning |
| --- | --- | --- |
| nothing | `experiment.run("workflow", entry="Orbit")` | Run the whole app. No edit |
| `prompt` | `experiment.run("prompt", edit, snapshot=..., compare=True)` | Run only the `answer` step, with and without the edit |
| `workflow` | `experiment.run("workflow", edit, entry="Orbit", compare=True)` | Run the whole app, with and without the edit |

Before you change anything, see what the app does today. Run this from the root of the tutorials checkout, with the environment from [First replay](first-replay.md).

```sh
.venv-start/bin/python start/first_report.py
```

```text
Visitor information: Orbit opens at 10:30 in Hall B.
```

This is workflow scope with no edit. Both steps ran with the wording in `RELEASE`, so nothing was changed.

## 3. Try your own wording

The second word after the file name replaces `Today: `. Keep the space at the end, inside the quotes. Run from the same directory.

```sh
.venv-start/bin/python start/first_report.py prompt "Welcome: " | grep '"result"'
```

```text
    "result": "Visitor information: Orbit opens at 10:30 in Hall B.",
    "result": "Welcome: Orbit opens at 10:30 in Hall B.",
```

This ran in prompt scope: only the `answer` step, once per arm. The first line is the baseline and is the same as before. Only the candidate follows your wording.

## 4. Edit a field that does not exist

The third word names the field to edit. The release has no field called `tone`. Run from the same directory.

```sh
.venv-start/bin/python start/first_report.py prompt "Today: " tone 2>&1 | tail -n 1
```

```text
ValueError: unknown step or field
```

An edit can only change a field that the release already has. The run stops before it prints a report.

**Limit.** The model here is a stand-in function. This page shows that your wording reached the call. It says nothing about how a real model would answer.

## If something went wrong

- `No module named 'contextplay'`: run with `.venv-start/bin/python`. See [SDK not in this interpreter](../reference/troubleshooting.md#sdk-not-in-this-interpreter).
- `can't open file` for `start/first_report.py`: you are not in the root of the tutorials checkout. `cd` into `contextplay-tutorials` and run the command again.
- `ValueError: unknown step or field` when you did not expect it: the edit names a step or field that is not in `RELEASE`. Leave the third word out, or type `prefix`.

## Next

- [Every field of the report](full-report.md)
- [Pick your framework](../quickstarts/README.md)
- [Start here](README.md)
