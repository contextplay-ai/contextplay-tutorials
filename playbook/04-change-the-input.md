# Change the input, keep the edit

**Beginner** · 15 minutes · Python 3.13 · Rust planner · offline

[Start here](../start/README.md) · [Quickstarts](../quickstarts/README.md) · [Playbook](README.md) · [Glossary](../reference/glossary.md)

The evening low tide is at 17:25, and the team wants the writer to say inspect. Does one draft behave the same for a different reading? And can you reuse what the workflow passed to the writer without running it again? Everything here runs on your machine with synthetic data. No server, account or model key.

## Goal

Run one draft against a new input in both scopes, then save the workflow [handoff](../reference/glossary.md#handoff) and replay from that [saved input](../reference/glossary.md#saved-input), checked by its receipt.

## When to use it

Use `--input` when a draft must hold for more than the fixture value. Use `--save` and `--saved` when you want prompt scope to start from exactly what the workflow produced. Use synthetic values only. The saved file contains readable data.

## Steps

Run from the root of your `contextplay-examples` clone, with the environment and `CONTEXTPLAY_PLANNER_EXECUTABLE` from [Set up once](README.md#set-up-once).

### 1. Try a new input in prompt scope

In prompt scope, `--input` is the writer input: a time.

```sh
.venv-demo/bin/python scripts/replay.py langgraph prompt --input '17:25' --edit 'Inspect the gate' > evening-prompt.json
```

### 2. Try the same input in workflow scope

In workflow scope, `--input` is the workflow entry: a full tide board line.

```sh
.venv-demo/bin/python scripts/replay.py langgraph workflow --input 'North Pier low tide: 17:25.' --edit 'Inspect the gate' > evening-workflow.json
.venv-demo/bin/python -c 'import json; p, w = (json.load(open(f))["arms"]["candidate"] for f in ("evening-prompt.json", "evening-workflow.json")); print(p["result"]); print(w["result"]); print(p["writer_request_sha256"] == w["writer_request_sha256"])'
```

```text
Inspect the gate at 17:25.
Inspect the gate at 17:25.
True
```

Both candidates return **Inspect the gate at 17:25.** The writer received the same request in both scopes.

### 3. Save the workflow handoff

`--save` works only in workflow scope and only with a new path. Only the candidate runs. The report gains `saved_sha256`, the receipt for the file.

```sh
.venv-demo/bin/python scripts/replay.py langgraph workflow --save handoff.json > run.json
receipt=$(.venv-demo/bin/python -c 'import json; print(json.load(open("run.json"))["saved_sha256"])')
```

`handoff.json` holds the workflow entry, a reconstructed base request with the text `06:40` and the original instruction, the candidate's request digest as `candidate_sha256`, and an `expires` time one hour ahead. Store the receipt apart from the file in real use.

### 4. Replay from the saved input

```sh
.venv-demo/bin/python scripts/replay.py langgraph prompt --saved handoff.json --sha256 "$receipt" --compare > saved-prompt.json
.venv-demo/bin/python scripts/replay.py langgraph workflow --saved handoff.json --sha256 "$receipt" > saved-workflow.json
.venv-demo/bin/python -c 'import json; s = json.load(open("handoff.json")); p, w = (json.load(open(f))["arms"]["candidate"] for f in ("saved-prompt.json", "saved-workflow.json")); print(p["result"], p["trace"]); print(w["result"], w["trace"]); print(p["writer_request_sha256"] == s["candidate_sha256"] == w["writer_request_sha256"])'
```

```text
Close the survey gate at 06:40. ['writer']
Close the survey gate at 06:40. ['root', 'extract', 'writer']
True
```

Prompt scope used the saved text without running extraction. Workflow scope ran extraction again and the launcher checked that it produced the same text. Both requests match the digest recorded at save time.

### 5. See a changed file refused

```sh
sed 's/06:40/06:41/' handoff.json > changed.json
.venv-demo/bin/python scripts/replay.py langgraph prompt --saved changed.json --sha256 "$receipt"
```

```text
Experiment refused. Check the pinned script, dependencies, planner, inputs and budget.
```

The receipt no longer matches, so nothing runs.

### 6. Delete this play's files

Run from the root of your clone. Keep `prompt.json` and `workflow.json`: play 5 reads them.

```sh
rm evening-prompt.json evening-workflow.json run.json handoff.json changed.json saved-prompt.json saved-workflow.json
```

## Check

| Command | Scope | Expected candidate | Trace |
| --- | --- | --- | --- |
| `--input '17:25' --edit 'Inspect the gate'` | Prompt | Inspect the gate at 17:25. | `writer` |
| `--input 'North Pier low tide: 17:25.' --edit 'Inspect the gate'` | Workflow | Inspect the gate at 17:25. | `root` → `extract` → `writer` |
| `--saved handoff.json --sha256 "$receipt" --compare` | Prompt | Close the survey gate at 06:40. | `writer` |
| `--saved handoff.json --sha256 "$receipt"` | Workflow | Close the survey gate at 06:40. | `root` → `extract` → `writer` |
| `--saved changed.json --sha256 "$receipt"` | Prompt | Experiment refused. | none |

## If it does not match

- Refused with `--saved`: the receipt is wrong, the file changed, or more than one hour passed since the save. Save again. See [experiment refused](../reference/troubleshooting.md#experiment-refused).
- Refused with `--save`: the path already exists, or the scope is `prompt`. Choose a new path and use `workflow`.
- Refused with `--input`: the value does not fit the profile pattern. Prompt scope takes `HH:MM`. Workflow scope takes a line such as `North Pier low tide: 17:25.`

**Limit.** The receipt detects file changes only when it is stored separately. Anyone who controls both the receipt and the file can replace both. The one-hour window, build identity, input checks and source pin still apply.

## What to record

In the [decision record](decision-record.md) under **Other inputs**, list each input you tried, the scope, the candidate answer, and whether the candidate `writer_request_sha256` matched across scopes. Note whether a saved handoff was used and that the files were deleted.

## Next

[Play 5: Decide](05-decide.md) · [Saved input in the glossary](../reference/glossary.md#saved-input) · [Playbook](README.md)
