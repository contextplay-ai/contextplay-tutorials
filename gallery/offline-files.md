# Offline example files

**Reference** · 63 files · Git, uv, Python 3.13 · offline after install

You want an example that runs without an account or a key. Which file do you open, what should it print, and what can you do with it next? This page lists every offline example file in the ContextPlay repositories. They use synthetic data and a stand-in for the model. For examples that call Claude or OpenAI, open the [example gallery](README.md).

## Run one now

Clone the examples repository and run the Plain Python team. It uses only the standard library, so any Python from 3.11 up runs it. Observing it later needs Python 3.12 or later.

```sh
git clone https://github.com/contextplay-ai/contextplay-examples.git
cd contextplay-examples
python3 -I python/standalone/team.py
```

It prints **P-104 | DISPATCH TO Dock 7**. The routing researcher looked up the destination and the label writer used it. Nothing was observed or replayed.

## Two sets of 24

The examples repository contains two sets of 24 files. They share the count, the six frameworks and the four lesson names. They are different files with different jobs.

| Set | Where | Imports ContextPlay | Story | Start with |
| --- | --- | --- | --- | --- |
| Standalone scripts | `<track>/standalone/` | No | Tide board, parcel, inventory | Run it unchanged, then [observe](../reference/glossary.md#observation) it |
| [Museum lessons](#museum-lessons) | `<track>/` | Yes | Orbit museum | Run it, then compare both [scopes](../reference/glossary.md#scope) in the lab |

Each set has one file per [track](../reference/glossary.md#track) and [lesson](../reference/glossary.md#lesson): six tracks times `prompt`, `chain`, `tools` and `team`. A standalone file is an ordinary app that you can copy into an empty folder. A museum lesson emits events through the SDK and feeds the comparison runner. The [fixture map](fixtures.md) shows which story appears where.

## Set up

In the `contextplay-examples` folder, make an environment for one framework. These lines use LangGraph.

```sh
uv venv --python 3.13 .venv-demo
uv pip install --python .venv-demo/bin/python \
  -r langgraph/standalone/requirements.txt contextplay==0.1.0
```

For another framework, put its folder name in place of `langgraph` and make a separate environment. Google ADK and CrewAI cannot share one.

This line runs a file from the root of the clone and counts its calls.

```sh
.venv-demo/bin/python scripts/observe.py langgraph langgraph/standalone/chain.py
```

```text
Open the survey gate at 06:40.
ContextPlay langgraph · complete · graph=1, model=2 · dropped=0 · run <run id>
```

For a Plain Python file, also pass `--config python/standalone/observe.yaml`, before the word `python`. That file names the functions to count.

## How to read a row

| Rating | Meaning | Lessons |
| --- | --- | --- |
| Beginner | One model call, or two calls with a handoff | `prompt`, `chain`, the SDK starters |
| Intermediate | A tool call is involved | `tools` |
| Advanced | Several agents, orchestration, streaming, or observation outside Python | `team`, Go, Java, streaming |

**Can do** lists what the file supports. Run prints the answer as written. Observe records metadata about each call and nothing else: no prompt text, tool results or responses. [Replay](../reference/glossary.md#replay) runs again with an edit applied. Observation alone never enables replay.

**Setup** says what you need, and links the page that uses the file, if there is one. File links open the source on GitHub.

| Setup | You need |
| --- | --- |
| A | Python 3.11 or later and `contextplay==0.1.0` |
| B | The clone and the environment from [Set up](#set-up) |
| B+ | B, and Rust 1.89 or later to build the [planner](../reference/glossary.md#planner) |
| C | The [pinned core](../README.md#set-up-the-pinned-core) of the labs |
| E | Node.js 20 or later |
| F | Go 1.22 or later for Go, or JDK 25 or later for Java. [Go observation](#go-observation) has the clone and the commands |

## Beginner

### Standalone scripts: prompt and chain

| File | Framework | What it teaches | Expected output | Can do | Setup |
| --- | --- | --- | --- | --- | --- |
| [`python/standalone/prompt.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/python/standalone/prompt.py) | Plain Python | One fixture model call formats a handling label. | FRAGILE \| Glass jars | Run · Observe | B |
| [`python/standalone/chain.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/python/standalone/chain.py) | Plain Python | The first model call normalizes the contents. The second uses the normalized text to format the label. | FRAGILE \| Glass Laboratory Jars | Run · Observe · Replay | B, B+ to replay |
| [`langgraph/standalone/prompt.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/langgraph/standalone/prompt.py) | LangGraph | One model call drafts a reminder. | Check the tide board before opening North Pier. | Run · Observe | B |
| [`langgraph/standalone/chain.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/langgraph/standalone/chain.py) | LangGraph | A second model call receives the time extracted by the first. | Open the survey gate at 06:40. | Run · Observe · Replay | B, B+ to replay |
| [`langchain/standalone/prompt.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/langchain/standalone/prompt.py) | LangChain | One model call drafts a reminder. | Check the tide board before opening North Pier. | Run · Observe | B |
| [`langchain/standalone/chain.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/langchain/standalone/chain.py) | LangChain | A second model call receives the time extracted by the first. | Open the survey gate at 06:40. | Run · Observe · Replay | B, B+ to replay |
| [`deepagents/standalone/prompt.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/deepagents/standalone/prompt.py) | Deep Agents | One model call drafts a reminder. | Check the tide board before opening North Pier. | Run · Observe | B |
| [`deepagents/standalone/chain.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/deepagents/standalone/chain.py) | Deep Agents | A second model call receives the time extracted by the first. | Open the survey gate at 06:40. | Run · Observe · Replay | B, B+ to replay |
| [`adk/standalone/prompt.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/adk/standalone/prompt.py) | Google ADK | Give a writer one repair request. | Order note: Gasket kit GX-42 is needed Friday. | Run · Observe | B |
| [`adk/standalone/chain.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/adk/standalone/chain.py) | Google ADK | Pass an extractor's draft to a writer using ADK session state. | Dispatch note: Reserve two Gasket kit GX-42 units. | Run · Observe · Replay | B, B+ to replay |
| [`crewai/standalone/prompt.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/crewai/standalone/prompt.py) | CrewAI | Give a writer one repair request. | Order note: Gasket kit GX-42 is needed Friday. | Run · Observe | B |
| [`crewai/standalone/chain.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/crewai/standalone/chain.py) | CrewAI | Pass an extraction task's output to a writer via task context. | Dispatch note: Reserve two Gasket kit GX-42 units. | Run · Observe · Replay | B, B+ to replay |

### Replay a standalone chain

Each `chain.py` has a replay [profile](../reference/glossary.md#profile) beside it. The profile registers the writer, so you can try a new instruction on that one call. Prompt scope runs only `writer`, with 1 inference per arm. Workflow scope runs `root`, `extract` and `writer`, with 2 inferences per arm. Both scopes return the same candidate.

| Profile | Framework | Baseline | Candidate |
| --- | --- | --- | --- |
| [`python/standalone/replay.yaml`](https://github.com/contextplay-ai/contextplay-examples/blob/main/python/standalone/replay.yaml) | Plain Python | FRAGILE \| Glass Laboratory Jars | HANDLE GENTLY \| Glass Laboratory Jars |
| [`langgraph/standalone/replay.yaml`](https://github.com/contextplay-ai/contextplay-examples/blob/main/langgraph/standalone/replay.yaml) | LangGraph | Open the survey gate at 06:40. | Close the survey gate at 06:40. |
| [`langchain/standalone/replay.yaml`](https://github.com/contextplay-ai/contextplay-examples/blob/main/langchain/standalone/replay.yaml) | LangChain | Open the survey gate at 06:40. | Close the survey gate at 06:40. |
| [`deepagents/standalone/replay.yaml`](https://github.com/contextplay-ai/contextplay-examples/blob/main/deepagents/standalone/replay.yaml) | Deep Agents | Open the survey gate at 06:40. | Close the survey gate at 06:40. |
| [`adk/standalone/replay.yaml`](https://github.com/contextplay-ai/contextplay-examples/blob/main/adk/standalone/replay.yaml) | Google ADK | Dispatch note: Reserve two Gasket kit GX-42 units. | Priority dispatch: Reserve two Gasket kit GX-42 units. |
| [`crewai/standalone/replay.yaml`](https://github.com/contextplay-ai/contextplay-examples/blob/main/crewai/standalone/replay.yaml) | CrewAI | Dispatch note: Reserve two Gasket kit GX-42 units. | Priority dispatch: Reserve two Gasket kit GX-42 units. |

[Replay a reviewed app with the launcher](https://contextplay-ai.github.io/contextplay/docs/handbook/replay-launcher.html) installs the planner and replays one of these files step by step.

### SDK starters

These are the smallest programs that compare a [baseline](../reference/glossary.md#baseline) with a [candidate](../reference/glossary.md#candidate). The Python starters need only `contextplay==0.1.0` and Python 3.11 or newer. `python/quickstart.py` lives in the examples checkout, and `tutorial.py` in this repository.

| File | Framework | What it teaches | Expected output | Can do | Setup |
| --- | --- | --- | --- | --- | --- |
| [`python/quickstart.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/python/quickstart.py) | Plain Python | Render an edited request, call a provider and compose two steps in an Experiment. | Today: Orbit opens at 10:30 in Hall B., then rejected before inference | Run · Replay | B |
| [`tutorial.py`](../tutorial.py) | Plain Python | Try one edit in both scopes, then reject a changed saved input. | Today: Orbit opens at 10:30 in Hall B., then rejected before inference | Run · Replay | A · [First replay](../start/first-replay.md) |
| [`experiment.mjs`](../quickstarts/starters/experiment.mjs), based on the example in the [Node.js SDK README](https://github.com/contextplay-ai/contextplay/blob/main/sdk/typescript/README.md) | Node.js | Run one edit in both scopes with two plain functions. | Open at 06:40 → Close at 06:40 | Run · Replay | E · [Node.js](../quickstarts/node.md) |

## Intermediate

### Standalone scripts: tools

| File | Framework | What it teaches | Expected output | Can do | Setup |
| --- | --- | --- | --- | --- | --- |
| [`python/standalone/tools.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/python/standalone/tools.py) | Plain Python | A local manifest lookup supplies the destination for a routing label. | P-104 \| ROUTE TO Dock 7 | Run · Observe | B |
| [`langgraph/standalone/tools.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/langgraph/standalone/tools.py) | LangGraph | The model requests `read_tide_board` and uses its returned reading. | North Pier: low tide at 06:40. | Run · Observe | B |
| [`langchain/standalone/tools.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/langchain/standalone/tools.py) | LangChain | The model requests `read_tide_board` and uses its returned reading. | North Pier: low tide at 06:40. | Run · Observe | B |
| [`deepagents/standalone/tools.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/deepagents/standalone/tools.py) | Deep Agents | The model requests `read_tide_board` and uses its returned reading. | North Pier: low tide at 06:40. | Run · Observe | B |
| [`adk/standalone/tools.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/adk/standalone/tools.py) | Google ADK | Ask ADK to run `lookup_supplier` and use the returned stock record. | Stock note: Cedar Parts has 7 GX-42 kits and ships Thursday. | Run · Observe | B |
| [`crewai/standalone/tools.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/crewai/standalone/tools.py) | CrewAI | Issue a local `lookup_supplier` action through the CrewAI tool loop. | Stock note: Cedar Parts has 7 GX-42 kits and ships Thursday. | Run · Observe | B |

## Advanced

### Standalone scripts: team

| File | Framework | What it teaches | Expected output | Can do | Setup |
| --- | --- | --- | --- | --- | --- |
| [`python/standalone/team.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/python/standalone/team.py) | Plain Python | The routing researcher passes the lookup result to the label writer. | P-104 \| DISPATCH TO Dock 7 | Run · Observe | B |
| [`langgraph/standalone/team.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/langgraph/standalone/team.py) | LangGraph | The survey agent calls the tool and the dispatch agent receives its result. | Field dispatch for North Pier: low tide at 06:40. | Run · Observe | B |
| [`langchain/standalone/team.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/langchain/standalone/team.py) | LangChain | The survey agent calls the tool and the dispatch agent receives its result. | Field dispatch for North Pier: low tide at 06:40. | Run · Observe | B |
| [`deepagents/standalone/team.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/deepagents/standalone/team.py) | Deep Agents | The survey agent calls the tool and the dispatch agent receives its result. | Field dispatch for North Pier: low tide at 06:40. | Run · Observe | B |
| [`adk/standalone/team.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/adk/standalone/team.py) | Google ADK | Give tool access to a researcher and pass the findings to a writer. | Buyer brief: Cedar Parts has 7 GX-42 kits and ships Thursday. Reserve two kits today. | Run · Observe | B |
| [`crewai/standalone/team.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/crewai/standalone/team.py) | CrewAI | Give tool access to a researcher and pass the findings to a writer. | Buyer brief: Cedar Parts has 7 GX-42 kits and ships Thursday. Reserve two kits today. | Run · Observe | B |

### Go observation

Observe: yes. Edit and replay locally: no. Clone core together with its examples, in the directory where you keep your projects, and run a lesson from the folder of the Go client. The two settings stop Go from downloading anything.

```sh
git clone --recurse-submodules https://github.com/contextplay-ai/contextplay.git
cd contextplay/sdk/go-client
GOPROXY=off GOWORK=off go run ../../examples/go/main.go team
```

It writes one JSON object with `lesson`, `answer`, `catalog_reads`, `messages_staged` and `events`. For another lesson, put its name in place of `team`.

| File and lesson | What the lesson observes | Expected answer | Can do | Setup |
| --- | --- | --- | --- | --- |
| [`go/main.go`](https://github.com/contextplay-ai/contextplay-examples/blob/main/go/main.go) `prompt` | Answer from a supplied fact | Today: Orbit opens at 10:30 in Hall B. | Run · Observe | F |
| [`go/main.go`](https://github.com/contextplay-ai/contextplay-examples/blob/main/go/main.go) `chain` | Research from a supplied fact, then answer | Today: Orbit opens at 10:30 in Hall B. | Run · Observe | F |
| [`go/main.go`](https://github.com/contextplay-ai/contextplay-examples/blob/main/go/main.go) `tools` | Read the catalog, then answer | Today: Orbit opens at 10:30 in Hall B. | Run · Observe | F |
| [`go/main.go`](https://github.com/contextplay-ai/contextplay-examples/blob/main/go/main.go) `team` | A researcher reads the catalog and researches. A guide answers and stages one message for preview. | Today: Orbit opens at 10:30 in Hall B. | Run · Observe | F |

### Java observation

Observe: yes. Edit and replay locally: no. The lessons mirror the Go set. From the root of the same `contextplay` clone, compile the client's recorder and run a lesson.

```sh
javac -d tmp/client sdk/jvm-client/src/main/java/ai/contextplay/ObservationRecorder.java
java -cp tmp/client examples/jvm/Museum.java team
```

| File and lesson | What the lesson observes | Expected answer | Can do | Setup |
| --- | --- | --- | --- | --- |
| [`jvm/Museum.java`](https://github.com/contextplay-ai/contextplay-examples/blob/main/jvm/Museum.java) `prompt` | Model callback `answer` | Today: Orbit opens at 10:30 in Hall B. | Run · Observe | F |
| [`jvm/Museum.java`](https://github.com/contextplay-ai/contextplay-examples/blob/main/jvm/Museum.java) `chain` | Model callbacks `research`, `answer` | Today: Orbit opens at 10:30 in Hall B. | Run · Observe | F |
| [`jvm/Museum.java`](https://github.com/contextplay-ai/contextplay-examples/blob/main/jvm/Museum.java) `tools` | Model callback `answer` after one catalog read | Today: Orbit opens at 10:30 in Hall B. | Run · Observe | F |
| [`jvm/Museum.java`](https://github.com/contextplay-ai/contextplay-examples/blob/main/jvm/Museum.java) `team` | `research`, `answer` under separate agents, one staged message | Today: Orbit opens at 10:30 in Hall B. | Run · Observe | F |

### Streaming

Each stream example takes a mode as its last argument. Start with `complete`, then try `gap`, which ends `incomplete`. The [streaming guide](https://github.com/contextplay-ai/contextplay-examples/blob/main/streaming/README.md) lists every mode.

For Go and Java, use the commands above with `go/stream/main.go` or `jvm/stream/StreamMuseum.java`, and the mode in place of the lesson.

**Not verified here.** The Node.js stream needs the SDK built from a core checkout.

| File | Framework | What it teaches | Result for `complete` | Can do | Setup |
| --- | --- | --- | --- | --- | --- |
| [`streaming/push.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/streaming/push.py) | Plain Python | Count callback delivery, then compare a sequence gap, early stop, cancellation and retry. | complete | Run · Observe | B |
| [`streaming/push.mjs`](https://github.com/contextplay-ai/contextplay-examples/blob/main/streaming/push.mjs) | Node.js | The same callback stream with the Node.js SDK built from source. | complete | Run · Observe | core checkout · [Node.js](../quickstarts/node.md) |
| [`go/stream/main.go`](https://github.com/contextplay-ai/contextplay-examples/blob/main/go/stream/main.go) | Go | Pass native chunks through one model callback and check pull and close counts. | complete | Run · Observe | F |
| [`jvm/stream/StreamMuseum.java`](https://github.com/contextplay-ai/contextplay-examples/blob/main/jvm/stream/StreamMuseum.java) | Java | Wrap one provider stream in the answer callback and keep native chunks intact. | complete | Run · Observe | F |

## Museum lessons

Every file prints **Visitor information: Orbit opens at 10:30 in Hall B.** and then a line that starts with `ContextPlay events:`. You can run, observe and replay each one. Setup: B, and C to compare both scopes in a lab. The link text says what the file teaches.

| Framework | `prompt` | `chain` | `tools` | `team` | Lab |
| --- | --- | --- | --- | --- | --- |
| Plain Python | [Call a binding](https://github.com/contextplay-ai/contextplay-examples/blob/main/python/prompt.py) | [Pass a result](https://github.com/contextplay-ai/contextplay-examples/blob/main/python/chain.py) | [Observe a function](https://github.com/contextplay-ai/contextplay-examples/blob/main/python/tools.py) | [Split roles](https://github.com/contextplay-ai/contextplay-examples/blob/main/python/team.py) | [Plain Python lab](../labs/python.md) |
| LangGraph | [Wrap a node](https://github.com/contextplay-ai/contextplay-examples/blob/main/langgraph/prompt.py) | [Discover edges](https://github.com/contextplay-ai/contextplay-examples/blob/main/langgraph/chain.py) | [Dispatch a ToolNode](https://github.com/contextplay-ai/contextplay-examples/blob/main/langgraph/tools.py) | [Fork subgraph output](https://github.com/contextplay-ai/contextplay-examples/blob/main/langgraph/team.py) | [LangGraph lab](../labs/langgraph.md) |
| LangChain | [Add middleware](https://github.com/contextplay-ai/contextplay-examples/blob/main/langchain/prompt.py) | [Compose runnables](https://github.com/contextplay-ai/contextplay-examples/blob/main/langchain/chain.py) | [Return a tool message](https://github.com/contextplay-ai/contextplay-examples/blob/main/langchain/tools.py) | [Expose an agent as a tool](https://github.com/contextplay-ai/contextplay-examples/blob/main/langchain/team.py) | [LangChain lab](../labs/langchain.md) |
| Deep Agents | [Observe a writer](https://github.com/contextplay-ai/contextplay-examples/blob/main/deepagents/prompt.py) | [Isolate histories](https://github.com/contextplay-ai/contextplay-examples/blob/main/deepagents/chain.py) | [Record a source](https://github.com/contextplay-ai/contextplay-examples/blob/main/deepagents/tools.py) | [Delegate a task](https://github.com/contextplay-ai/contextplay-examples/blob/main/deepagents/team.py) | [Deep Agents lab](../labs/deepagents.md) |
| Google ADK | [Run an agent](https://github.com/contextplay-ai/contextplay-examples/blob/main/adk/prompt.py) | [Pass session state](https://github.com/contextplay-ai/contextplay-examples/blob/main/adk/chain.py) | [Call a function](https://github.com/contextplay-ai/contextplay-examples/blob/main/adk/tools.py) | [Sequence agents](https://github.com/contextplay-ai/contextplay-examples/blob/main/adk/team.py) | [Google ADK lab](../labs/adk.md) |
| CrewAI | [Assign a task](https://github.com/contextplay-ai/contextplay-examples/blob/main/crewai/prompt.py) | [Supply task context](https://github.com/contextplay-ai/contextplay-examples/blob/main/crewai/chain.py) | [Enable a task tool](https://github.com/contextplay-ai/contextplay-examples/blob/main/crewai/tools.py) | [Build a crew](https://github.com/contextplay-ai/contextplay-examples/blob/main/crewai/team.py) | [CrewAI lab](../labs/crewai.md) |

## Next

- [Fixture map](fixtures.md) says which story each file tells.
- [Replay a reviewed app with the launcher](https://contextplay-ai.github.io/contextplay/docs/handbook/replay-launcher.html) uses the Plain Python chain.
- [Troubleshooting](../reference/troubleshooting.md)
