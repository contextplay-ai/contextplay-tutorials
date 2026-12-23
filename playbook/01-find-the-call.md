# Find the call that writes the words

**Beginner** · 5 minutes · Python 3.11 or later, an Anthropic key · needs network

You want replies to say "today". Your app makes two model calls, and each has its own instruction. Which one do you change?

Look before you guess. Run the app once and print what each call was told and what it answered.

You need the folder and `desk.py` from [Set up once](README.md#set-up-once). This play makes two model calls.

## 1. Save this as `find_the_call.py`

```python
from desk import RELEASE, experiment

first = experiment.run("workflow", entry="When does Orbit open?")["candidate"]
for call in first["calls"]:
    print(call["step"])
    print("  told to ", RELEASE[call["step"]]["instruction"])
    print("  answered", call["response"])
print("The visitor reads:", first["result"])
```

`experiment.run("workflow", ...)` runs the whole app on one question. A single run is always named `candidate`, even without an edit. `first["calls"]` holds its model calls in order.

## 2. Run it

```sh
.venv/bin/python find_the_call.py
```

```text
find
  told to  Look up the time and the hall. Use one sentence.
  answered Orbit opens at 10:30 in Hall B.
answer
  told to  Greet the visitor. Then answer from the notes in one sentence.
  answered Welcome! Orbit opens at 10:30 in Hall B.
The visitor reads: Welcome! Orbit opens at 10:30 in Hall B.
```

These lines come from a scripted test model, so your wording will differ.

## 3. Pick the call

Compare each answer with the last line. `find` returned the bare fact. `answer` wrote the sentence that the visitor reads. So `answer` is the call to edit.

It is not always the last call. If the time were wrong, you would look at `find` first, because `answer` only repeats what it was given.

## If it does not match

- **`No module named 'desk'`**: `desk.py` is in another folder. Save both files in the same folder.
- **`Could not resolve authentication method`**: the key is not set in this terminal. Run the `export` line again.

## Next

- [Play 2: Try the edit on one call](02-edit-one-call.md)
- [Playbook](README.md)
