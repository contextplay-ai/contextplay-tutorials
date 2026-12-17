# Decide: keep, revise or drop

**Beginner** · 10 minutes · Python 3.13 · offline

[Start here](../start/README.md) · [Quickstarts](../quickstarts/README.md) · [Playbook](README.md) · [Glossary](../reference/glossary.md)

You have two reports for **Close the survey gate**: one from prompt scope, one from the full workflow. Is that enough to keep the draft? What would make you revise it, or drop it? Everything here runs on your machine with synthetic data. No server, account or model key.

## Goal

Turn the report fields into a one-page [decision record](decision-record.md) and choose one of three outcomes: keep, revise or drop.

## When to use it

Use this play at the end of every edit, including the ones you drop. A dropped draft with a record saves the next person from trying it again.

## Steps

Run from the root of your `contextplay-examples` clone, with the environment from [Set up once](README.md#set-up-once). You need `prompt.json` from [play 2](02-edit-one-call.md) and `workflow.json` from [play 3](03-run-the-workflow.md).

### 1. Summarize both reports

This prints only the fields the record needs. It reads the two files and changes nothing.

```sh
.venv-demo/bin/python - prompt.json workflow.json <<'EOF'
import json, sys
prompt, workflow = (json.load(open(path)) for path in sys.argv[1:])
print("binding:", prompt["binding"])
print("same draft in both scopes:", prompt["draft"] == workflow["draft"])
print("same release in both scopes:", prompt["release"] == workflow["release"])
for report in (prompt, workflow):
    for arm, value in report["arms"].items():
        print(report["scope"], arm, "|", value["result"], "|", ", ".join(value["trace"]), "|", value["inferences"], "|", value["target"])
for arm in ("baseline", "candidate"):
    same = prompt["arms"][arm]["writer_request_sha256"] == workflow["arms"][arm]["writer_request_sha256"]
    print(arm, "request matches across scopes:", same)
EOF
```

```text
binding: langgraph/writer
same draft in both scopes: True
same release in both scopes: True
prompt baseline | Open the survey gate at 06:40. | writer | 1 | visited
prompt candidate | Close the survey gate at 06:40. | writer | 1 | visited
workflow baseline | Open the survey gate at 06:40. | root, extract, writer | 2 | visited
workflow candidate | Close the survey gate at 06:40. | root, extract, writer | 2 | visited
baseline request matches across scopes: True
candidate request matches across scopes: True
```

`same release in both scopes` compares the two `release` digests. Both come from the profile's `base` value, so the line shows that both reports compared against the same release. It does not show that nobody changed the release elsewhere.

### 2. Copy the template

Open the [decision record template](decision-record.md), copy its block into a new file next to your change, and fill each line from the summary above and from the notes you took in plays 1 to 4.

### 3. Apply the five tests

Answer each question from a field, not from memory.

| Question | Field | Keep needs |
| --- | --- | --- |
| Does the candidate say what you intended? | `arms.candidate.result` in both scopes | Yes, in both |
| Did the edit reach the same request with real upstream steps? | candidate `writer_request_sha256`, prompt and workflow | Match |
| Did both scopes compare against the same release? | `release` in both reports | Match |
| Did only the planned steps run? | `trace`, `inferences` and `target` per arm | `writer`, 1 and `root, extract, writer`, 2, all `visited` |
| Does it hold for other inputs? | your play 4 notes | Every input you tried |

### 4. Choose

- **Keep** when every row passes. Write the reason in one sentence. The local launcher has no release write operation, so keeping means handing the record to whoever reviews and releases context in your team. [Play 6](06-studio.md) shows where versions and releases live in the Studio.
- **Revise** when the wording is close but wrong, or fails for one input. Write the next draft in the record and go back to [play 2](02-edit-one-call.md) with `--edit`.
- **Drop** when the change belongs to a different call, or a mismatch has no explanation. Write what you learned, then return to [play 1](01-find-the-call.md) if the target was wrong.

### 5. Clean up

Delete the two reports. They can contain readable synthetic data. Play 4 already deleted the saved handoff, which expires after one hour anyway.

```sh
rm prompt.json workflow.json
```

## Check

| Check | Expected result |
| --- | --- |
| `same draft in both scopes` | True |
| `same release in both scopes` | True |
| Candidate answer, both scopes | Close the survey gate at 06:40. |
| `baseline request matches across scopes` | True |
| `candidate request matches across scopes` | True |
| Outcome for this fixture | Keep, if "close" is what the team wants |

## If it does not match

- A `KeyError` or `FileNotFoundError`: one of the reports is missing or came from a refused run. Repeat play 2 or play 3.
- `same draft in both scopes: False`: one of the runs used `--edit`. Rerun both scopes with the same draft.
- A request mismatch for the baseline: one run used `--input` or `--saved`. Rerun both with the fixture input.

**Limit.** A record built from this fixture proves that the edit reached the writer as planned. It says nothing about model quality, production behaviour or cost. A real decision also needs the evaluation and review your team requires.

## What to record

The finished [decision record](decision-record.md): target, both scopes, other inputs, the outcome, a one-sentence reason and the clean-up line.

## Next

[Decision record template](decision-record.md) · [Play 6: Take it to the Studio](06-studio.md) · [Playbook](README.md)
