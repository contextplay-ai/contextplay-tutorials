# CrewAI quickstart

**Beginner** · 5 minutes · Python 3.11 to 3.13, an Anthropic or OpenAI key · needs network

A visitor asks your museum help desk, "When does Orbit open?" You want the answer to start with "Today:", so you try one more sentence in the instruction and read the old and the new answer side by side.

## 1. Set up

In the directory where you keep your projects, run these lines with your own key in the last one.

```sh
mkdir museum-crewai
cd museum-crewai
python3 -m venv .venv
.venv/bin/python -m pip install contextplay==0.1.0 "crewai[anthropic]==1.15.52"
export CREWAI_TRACING_ENABLED=false
export ANTHROPIC_API_KEY="paste-your-key-here"
```

For OpenAI, replace the last line with `export OPENAI_API_KEY="paste-your-key-here"` and `export MODEL="openai/gpt-6.3-astra"`. [Choose a model and set up your key](https://contextplay-ai.github.io/contextplay/docs/handbook/example-real-models.html) covers other models, cost and data retention.

## 2. Save this as `simple_prompt.py`

```python
import logging
import os
from typing import Any

from crewai import LLM, Agent, BaseLLM, Crew, Task

from contextplay import Edit, Experiment

logging.getLogger("crewai").setLevel(logging.ERROR)  # hide its notes about token counting
# GPT-6 needs OpenAI's Responses API for tools. Claude ignores this setting.
llm = LLM(model=os.environ.get("MODEL", "anthropic/claude-opus-5-6"), api="responses")

INSTRUCTION = "Orbit opens at 10:30 in Hall B. Reply in one sentence."
RELEASE = {"reply": {"instruction": INSTRUCTION}}


def render(step, recipe, inputs):
    system, *turns = inputs["messages"]
    system["content"] += "\n\n" + recipe["instruction"]
    return {"messages": [system, *turns], "tools": inputs["tools"]}


def infer(step, request):
    return llm.call(request["messages"], tools=request["tools"])


class ThroughContextPlay(BaseLLM):
    """The model that CrewAI sees. It hands every call to ContextPlay."""

    step: str
    invoke: Any
    context_window_size: int = 200_000  # without it CrewAI assumes 4096 and cuts long tool results

    def supports_function_calling(self):  # without it CrewAI describes tools in the prompt text
        return True

    def call(self, messages, tools=None, **_):
        return self.invoke(self.step, {"messages": messages, "tools": tools})


def workflow(question, invoke):
    desk = Agent(
        role="Museum help desk",
        goal="Answer the visitor's question",
        backstory="You work at the front desk.",
        llm=ThroughContextPlay(model=llm.model, step="reply", invoke=invoke),
    )
    task = Task(description=question, expected_output="A reply to the visitor", agent=desk)
    return Crew(agents=[desk], tasks=[task]).kickoff().raw


experiment = Experiment(RELEASE, render, infer, workflow)
first = experiment.run("workflow", entry="When does Orbit open?")["candidate"]
print("app       ", first["result"])

edit = Edit("reply", "instruction", INSTRUCTION + " Start with 'Today:'.")
saved = first["calls"][0]
for arm, run in experiment.run("prompt", edit, snapshot=saved, compare=True).items():
    print(f"{arm:10} {run['result']}")
```

`RELEASE` holds the text you may edit. `render` adds it to CrewAI's system message and `infer` sends the request. `ThroughContextPlay` is the model your agent sees: it hands every call to `invoke`, so ContextPlay can save it. A single run is always named `candidate`, even without an edit.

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

**If it does not match.** `ANTHROPIC_API_KEY is required for model` means the key is not set in this terminal: run the `export` lines again. If the message asks for `OPENAI_API_KEY` and you use Claude, `MODEL` is left over from another framework: run `unset MODEL`. `No matching distribution found` means that `python3` is older than 3.11 or newer than 3.13. Install [Python 3.13](https://www.python.org/downloads/), delete the `.venv` folder and run the set-up lines again from `python3 -m venv .venv`, with `python3.13` in place of `python3`.

## What you just saw

Each line is one model call. `app` is the crew's own run. Then ContextPlay asked the model the saved question twice more, without running the crew again: once with the instruction you have today, the [`baseline`](../reference/glossary.md#baseline), and once with your [edit](../reference/glossary.md#edit), the [`candidate`](../reference/glossary.md#candidate). Repeating one saved call like this is called [prompt scope](../reference/glossary.md#prompt-scope).

The instruction is the only difference between the last two requests. To keep the edit, copy the new sentence into `INSTRUCTION` and put your next idea in `Edit`. ContextPlay never changes your file.

**Limit.** A live model can word the same answer differently each time. Run the comparison a few times before you decide.

## Next

- [Five CrewAI examples, step by step](https://contextplay-ai.github.io/contextplay/docs/handbook/example-crewai.html). This was the first. The others add your documents, tools and a team of agents.
- [Use ContextPlay in your own app](https://contextplay-ai.github.io/contextplay/docs/handbook/your-own-app.html)
