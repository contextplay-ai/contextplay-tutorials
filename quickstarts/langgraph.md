# LangGraph quickstart

**Beginner** · 5 minutes · Python 3.11 or later, an Anthropic or OpenAI key · needs network

A visitor asks your museum help desk, "When does Orbit open?" You want the answer to start with "Today:", so you try one more sentence in the instruction and read the old and the new answer side by side.

## 1. Set up

In the directory where you keep your projects, run these lines with your own key in the last one.

```sh
mkdir museum-langgraph
cd museum-langgraph
python3 -m venv .venv
.venv/bin/python -m pip install contextplay==0.1.0 langgraph==1.3.3 langchain==1.7.0 \
  langchain-anthropic==1.9.3 langchain-openai==1.8.11
export ANTHROPIC_API_KEY="paste-your-key-here"
```

For OpenAI, replace the last line with `export OPENAI_API_KEY="paste-your-key-here"` and `export MODEL="openai:gpt-6.3-astra"`. [Choose a model and set up your key](https://contextplay-ai.github.io/contextplay/docs/handbook/example-real-models.html) covers other models, cost and data retention.

## 2. Save this as `simple_prompt.py`

```python
import os

from langchain.chat_models import init_chat_model
from langgraph.graph import START, StateGraph
from typing_extensions import TypedDict

from contextplay import Edit, Experiment

model = init_chat_model(os.environ.get("MODEL", "anthropic:claude-opus-5-6"))

INSTRUCTION = "You run a museum help desk. Orbit opens at 10:30 in Hall B. Reply in one sentence."
RELEASE = {"reply": {"instruction": INSTRUCTION}}


def render(step, recipe, inputs):
    return [
        {"role": "system", "content": recipe["instruction"]},
        {"role": "user", "content": inputs},
    ]


def infer(step, request):
    return model.invoke(request).text


class State(TypedDict):
    question: str
    answer: str


def workflow(question, invoke):
    def reply(state):
        return {"answer": invoke("reply", state["question"])}

    graph = StateGraph(State)
    graph.add_node("reply", reply)
    graph.add_edge(START, "reply")
    return graph.compile().invoke({"question": question})["answer"]


experiment = Experiment(RELEASE, render, infer, workflow)
first = experiment.run("workflow", entry="When does Orbit open?")["candidate"]
print("app       ", first["result"])

edit = Edit("reply", "instruction", INSTRUCTION + " Start with 'Today:'.")
saved = first["calls"][0]
for arm, run in experiment.run("prompt", edit, snapshot=saved, compare=True).items():
    print(f"{arm:10} {run['result']}")
```

`RELEASE` holds the text you may edit. `render` builds a request from it and `infer` sends the request. In the graph's node, `invoke` stands where the model call would be, so ContextPlay can save that call. A single run is always named `candidate`, even without an edit.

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

**If it does not match.** `Anthropic authentication failed`, or `Missing credentials` with OpenAI, means the key is not set in this terminal: run the `export` lines again. `No matching distribution found` means that `python3` is older than 3.11. Install a newer [Python](https://www.python.org/downloads/), delete the `.venv` folder and run the set-up lines again from `python3 -m venv .venv`, with the new version in place of `python3`, for example `python3.13`.

## What you just saw

Each line is one model call. `app` is the graph's own run. Then ContextPlay asked the model the saved question twice more, without running the graph again: once with the instruction you have today, the [`baseline`](../reference/glossary.md#baseline), and once with your [edit](../reference/glossary.md#edit), the [`candidate`](../reference/glossary.md#candidate). Repeating one saved call like this is called [prompt scope](../reference/glossary.md#prompt-scope).

The instruction is the only difference between the last two requests. To keep the edit, copy the new sentence into `INSTRUCTION` and put your next idea in `Edit`. ContextPlay never changes your file.

**Limit.** A live model can word the same answer differently each time. Run the comparison a few times before you decide.

## Next

- [Five LangGraph examples, step by step](https://contextplay-ai.github.io/contextplay/docs/handbook/example-langgraph.html). This was the first. The others add your documents, tools and a team of agents.
- [Use ContextPlay in your own app](https://contextplay-ai.github.io/contextplay/docs/handbook/your-own-app.html)
