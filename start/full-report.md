# Every field of the report

**Beginner** · 10 minutes · Python 3.11+ · offline

The first replay printed four rows: two scopes, two arms. The SDK returned more than that. What else is in the report, and which lines show that the edit reached the answer step and nothing else changed?

Everything on this page runs on your machine with synthetic data. No server, account or model key.

## 1. Print the full report in prompt scope

Run this from the root of the tutorials checkout, with the environment from [First replay](first-replay.md). It runs only the `answer` step, once with the release and once with the edit `Today: `.

```sh
.venv-start/bin/python start/first_report.py prompt
```

```text
{
  "baseline": {
    "scope": "prompt",
    "revision": "<baseline digest>",
    "calls": [
      {
        "step": "answer",
        "inputs": "Orbit opens at 10:30 in Hall B.",
        "request": {
          "prefix": "Visitor information: ",
          "text": "Orbit opens at 10:30 in Hall B."
        },
        "response": "Visitor information: Orbit opens at 10:30 in Hall B.",
        "release": "<baseline digest>"
      }
    ],
    "result": "Visitor information: Orbit opens at 10:30 in Hall B.",
    "visited": true
  },
  "candidate": {
    "scope": "prompt",
    "revision": "<candidate digest>",
    "calls": [
      {
        "step": "answer",
        "inputs": "Orbit opens at 10:30 in Hall B.",
        "request": {
          "prefix": "Today: ",
          "text": "Orbit opens at 10:30 in Hall B."
        },
        "response": "Today: Orbit opens at 10:30 in Hall B.",
        "release": "<candidate digest>"
      }
    ],
    "result": "Today: Orbit opens at 10:30 in Hall B.",
    "visited": true
  }
}
```

Each digest prints as 64 hex characters. They are shortened here to show which ones are equal.

The report has two top-level blocks, `baseline` and `candidate`. Each block is an [arm](../reference/glossary.md#arm): one complete run. The two arms received the same input. The only difference between them is the edit, so the difference between the two results is the effect of the edit.

Three arguments in the `experiment.run` call shaped this run.

| Argument | Value | What it does |
| --- | --- | --- |
| First argument | `"prompt"` | Chooses prompt scope: run one call alone |
| `snapshot=` | `{"step": "answer", "inputs": CATALOG["Orbit"]}` | Names the call to run and supplies its input. You supply the input because `research` does not run |
| `compare=` | `True` | Adds the baseline arm. Without it the report has only the candidate arm |

## 2. Read one arm field by field

Look at the candidate arm. Every arm has the same five fields.

| Field | Value in the candidate arm | Meaning |
| --- | --- | --- |
| `scope` | `prompt` | The [scope](../reference/glossary.md#scope): how much of the app ran. Prompt scope runs one call alone |
| `revision` | The candidate digest | A [digest](../reference/glossary.md#digest) of the wording this arm used |
| `calls` | One entry | Every model call the arm made, in order |
| `result` | `Today: Orbit opens at 10:30 in Hall B.` | What the arm returned |
| `visited` | `true` | The arm reached the edited step |

The two `revision` values differ because the candidate wording contains your edit. You compare digests to check that two values are the same without reading them.

The baseline `revision` is the digest of the release. It is the value `tutorial.py` prints as `release` in [Read the report](read-the-report.md#the-four-fields). The candidate `revision` is the digest of the release with your edit applied. The release itself stays fixed.

Each entry in `calls` describes one model call.

| Field | Value in the candidate arm | Meaning |
| --- | --- | --- |
| `step` | `answer` | Which call this is |
| `inputs` | `Orbit opens at 10:30 in Hall B.` | The text the step was given |
| `request` | `prefix` and `text` | What `render` built. This is everything the model received |
| `response` | `Today: Orbit opens at 10:30 in Hall B.` | What `infer` returned |
| `release` | The candidate digest | The digest of the wording used for this call. It equals the arm's `revision`, so in the candidate arm it includes your edit |

**Check.** Compare the two `request` blocks. The `text` lines are identical. The `prefix` lines differ: `Visitor information: ` in the baseline, `Today: ` in the candidate. That one line is your edit.

## 3. Print the report in workflow scope

Prompt scope skipped `research`. Workflow scope runs the app from its start, so every step runs and the edited call gets its input from the step before it. That input is the [handoff](../reference/glossary.md#handoff). Run from the same directory.

```sh
.venv-start/bin/python start/first_report.py workflow | grep -E '"(scope|step|result)"'
```

The full report has the same shape as in step 1, with two entries in each `calls` list. The `grep` keeps the lines to read first.

```text
    "scope": "workflow",
        "step": "research",
        "step": "answer",
    "result": "Visitor information: Orbit opens at 10:30 in Hall B.",
    "scope": "workflow",
        "step": "research",
        "step": "answer",
    "result": "Today: Orbit opens at 10:30 in Hall B.",
```

The first four lines are the baseline arm and the last four are the candidate arm. Each arm ran `research`, then `answer`. The results are the same as in prompt scope.

| Scope | You supply | Steps in each arm | Use it to answer |
| --- | --- | --- | --- |
| Prompt | The input of one call, with `snapshot=` | `answer` | Does the edit change this one call the way I want? |
| Workflow | The input of the whole app, with `entry=` | `research`, `answer` | Does the edit still work when the call runs inside the app? |

**Check.** Run the command again without the `| grep ...` part and find the `answer` entry in the candidate arm. Its `request` is the same as the candidate `request` in step 1. The edited call received the same thing in both scopes. The `revision` values also match step 1, because the release did not change between runs.

## What you learned

- An edit changes one field of one step. It never rewrites the release.
- Each arm is one complete run. The baseline uses the release. The candidate uses your edit.
- `calls` lists what ran, and `request` shows what each call received.
- Equal digests mean equal values.

**Limit.** The model here is a stand-in function. This page proves that the edit reached the call and changed the request. It says nothing about how a real model would answer. You also supplied every input yourself. Replaying a call from a real app needs approved inputs, which later stages cover.

## Next

- [Pick your framework](../quickstarts/README.md)
- [Glossary](../reference/glossary.md)
- [Start here](README.md)
