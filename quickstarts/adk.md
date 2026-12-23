# Google ADK quickstart

**Beginner** · 5 minutes · Python 3.11 or later, an Anthropic or OpenAI key · needs network

A visitor asks your museum help desk, "When does Orbit open?" You want the answer to start with "Today:", so you try one more sentence in the instruction and read the old and the new answer side by side.

## 1. Set up

In the directory where you keep your projects, run these lines with your own key in the last one.

```sh
mkdir museum-adk
cd museum-adk
python3 -m venv .venv
.venv/bin/python -m pip install contextplay==0.1.0 google-adk==2.16.1 litellm==1.114.2
export ANTHROPIC_API_KEY="paste-your-key-here"
```

For OpenAI, replace the last line with `export OPENAI_API_KEY="paste-your-key-here"` and `export MODEL="openai/gpt-6.3-astra"`. [Choose a model and set up your key](https://contextplay-ai.github.io/contextplay/docs/handbook/example-real-models.html) covers other models, cost and data retention.

## 2. Save this as `simple_prompt.py`

```python
import asyncio
import logging
import os

import litellm
from google.adk.agents import LlmAgent
from google.adk.models.lite_llm import LiteLlm
from google.adk.runners import InMemoryRunner

from contextplay import Edit, Experiment

litellm.suppress_debug_info = True  # hide its help texts
logging.getLogger("LiteLLM").setLevel(logging.ERROR)  # hide its notes about event loops
model = LiteLlm(os.environ.get("MODEL", "anthropic/claude-opus-5-6"))

INSTRUCTION = "You run a museum help desk. Orbit opens at 10:30 in Hall B. Reply in one sentence."
RELEASE = {"reply": {"instruction": INSTRUCTION}}


def render(step, recipe, inputs):
    inputs.append_instructions([recipe["instruction"]])
    return inputs


def infer(step, request):
    async def ask():
        async for response in model.generate_content_async(request):
            return response

    return asyncio.run(ask())


def text(response):
    return "".join(part.text for part in response.content.parts if part.text and not part.thought)


def workflow(question, invoke):
    async def through_contextplay(callback_context, llm_request):
        return await asyncio.to_thread(invoke, "reply", llm_request)

    agent = LlmAgent(name="reply", model=model, before_model_callback=through_contextplay)
    events = asyncio.run(InMemoryRunner(agent).run_debug(question, quiet=True))
    return text(events[-1])


experiment = Experiment(RELEASE, render, infer, workflow)
first = experiment.run("workflow", entry="When does Orbit open?")["candidate"]
print("app       ", first["result"])

edit = Edit("reply", "instruction", INSTRUCTION + " Start with 'Today:'.")
saved = {"step": "reply", "inputs": first["calls"][0]["inputs"]}
for arm, run in experiment.run("prompt", edit, snapshot=saved, compare=True).items():
    print(f"{arm:10} {text(run['result'])}")
```

`RELEASE` holds the text you may edit. `render` adds it to the agent's request and `infer` sends the request. The agent's `before_model_callback` hands every model call to `invoke`, so ContextPlay can save it. A single run is always named `candidate`, even without an edit.

## 3. Run it

Use the same folder and terminal. One run makes three short model calls, billed to your key.

```sh
.venv/bin/python simple_prompt.py
```

```text
app        Orbit opens at 10:30 in Hall B.
baseline   Orbit opens at 10:30 in Hall B.
candidate  Today: Orbit opens at 10:30 in Hall B.
```

These lines come from a scripted test model, so your wording will differ. **Check** that only `candidate` starts with `Today:`.

**If it does not match.** `Missing Anthropic API Key`, or `Missing credentials` with OpenAI, means the key is not set in this terminal: run the `export` lines again. `No matching distribution found` means that `python3` is older than 3.11. Install a newer [Python](https://www.python.org/downloads/), delete the `.venv` folder and run the set-up lines again from `python3 -m venv .venv`, with the new version in place of `python3`, for example `python3.13`.

## What you just saw

Each line is one model call. `app` is the agent's own run. Then ContextPlay asked the model the saved question twice more, without running the agent again: once with the instruction you have today, the [`baseline`](../reference/glossary.md#baseline), and once with your [edit](../reference/glossary.md#edit), the [`candidate`](../reference/glossary.md#candidate). Repeating one saved call like this is called [prompt scope](../reference/glossary.md#prompt-scope).

The instruction is the only difference between the last two requests. To keep the edit, copy the new sentence into `INSTRUCTION` and put your next idea in `Edit`. ContextPlay never changes your file.

**Limit.** A live model can word the same answer differently each time. Run the comparison a few times before you decide.

## Next

- [Five Google ADK examples, step by step](https://contextplay-ai.github.io/contextplay/docs/handbook/example-adk.html). This was the first. The others add your documents, tools and a team of agents.
- [Use ContextPlay in your own app](https://contextplay-ai.github.io/contextplay/docs/handbook/your-own-app.html)
