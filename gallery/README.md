<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../brand/lockup-reverse.svg">
    <img src="../brand/lockup.svg" width="248" alt="ContextPlay">
  </picture>
</p>

# Example gallery

[Start here](../start/README.md) · [Quickstarts](../quickstarts/README.md) · [Playbook](../playbook/README.md) · [Glossary](../reference/glossary.md)

You found a workflow that looks like yours. Which file do you open, what should it print, and what can you do with it next? This page lists every runnable example across the ContextPlay repositories: 63 entries, each listed once.

Everything here runs on your machine with synthetic data. No server, account or model key. Installs use the network once.

## Two sets of 24

The examples repository contains two sets of 24 files. They share the count, the six frameworks and the four lesson names. They are different files with different jobs.

| Set | Also called | Where | Imports ContextPlay | Story | Start with |
| --- | --- | --- | --- | --- | --- |
| Standalone scripts | "24 independent scripts" | `<track>/standalone/` | No | Tide board, parcel, inventory | Run it unchanged, then [observe](../reference/glossary.md#observation) it |
| Museum lessons | "24 instrumented examples" | `<track>/` | Yes | Orbit museum | Run it, then compare both [scopes](../reference/glossary.md#scope) in the lab |

Each set has one file per [track](../reference/glossary.md#track) and [lesson](../reference/glossary.md#lesson): six tracks times `prompt`, `chain`, `tools` and `team`. A standalone file is an ordinary app that you can copy into an empty folder. A museum lesson emits events through the SDK and feeds the comparison runner. The [fixture map](fixtures.md) shows which story appears where.

## How to read a row

| Rating | Meaning | Lessons |
| --- | --- | --- |
| Beginner | One model call, or two calls with a handoff | `prompt`, `chain`, the SDK starters |
| Intermediate | A tool call is involved | `tools` |
| Advanced | Several agents, orchestration, streaming, or observation outside Python | `team`, Go, Java, streaming |

The ratings are the labels the examples repository already prints in its own tables.

**Can do** lists what the file supports. Run prints the answer as written. Observe records metadata about each call and nothing else: no prompt text, tool results or responses. [Replay](../reference/glossary.md#replay) runs again with an edit applied. Observation alone never enables replay.

**Setup** names the [install path](../start/before-you-begin.md#choose-an-install-path) and the matching quickstart. File links open the source on GitHub.

## Beginner

### Standalone scripts: prompt and chain

| File | Framework | What it teaches | Expected output | Can do | Setup |
| --- | --- | --- | --- | --- | --- |
| [`python/standalone/prompt.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/python/standalone/prompt.py) | Plain Python | One fixture model call formats a handling label. | FRAGILE \| Glass jars | Run · Observe | B · [Plain Python](../quickstarts/python.md) |
| [`python/standalone/chain.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/python/standalone/chain.py) | Plain Python | The first model call normalizes the contents. The second uses the normalized text to format the label. | FRAGILE \| Glass Laboratory Jars | Run · Observe · Replay | B, B+ to replay · [Plain Python](../quickstarts/python.md) |
| [`langgraph/standalone/prompt.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/langgraph/standalone/prompt.py) | LangGraph | One model call drafts a reminder. | Check the tide board before opening North Pier. | Run · Observe | B · [LangGraph](../quickstarts/langgraph.md) |
| [`langgraph/standalone/chain.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/langgraph/standalone/chain.py) | LangGraph | A second model call receives the time extracted by the first. | Open the survey gate at 06:40. | Run · Observe · Replay | B, B+ to replay · [LangGraph](../quickstarts/langgraph.md) |
| [`langchain/standalone/prompt.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/langchain/standalone/prompt.py) | LangChain | One model call drafts a reminder. | Check the tide board before opening North Pier. | Run · Observe | B · [LangChain](../quickstarts/langchain.md) |
| [`langchain/standalone/chain.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/langchain/standalone/chain.py) | LangChain | A second model call receives the time extracted by the first. | Open the survey gate at 06:40. | Run · Observe · Replay | B, B+ to replay · [LangChain](../quickstarts/langchain.md) |
| [`deepagents/standalone/prompt.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/deepagents/standalone/prompt.py) | Deep Agents | One model call drafts a reminder. | Check the tide board before opening North Pier. | Run · Observe | B · [Deep Agents](../quickstarts/deepagents.md) |
| [`deepagents/standalone/chain.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/deepagents/standalone/chain.py) | Deep Agents | A second model call receives the time extracted by the first. | Open the survey gate at 06:40. | Run · Observe · Replay | B, B+ to replay · [Deep Agents](../quickstarts/deepagents.md) |
| [`adk/standalone/prompt.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/adk/standalone/prompt.py) | Google ADK | Give a writer one repair request. | Order note: Gasket kit GX-42 is needed Friday. | Run · Observe | B · [Google ADK](../quickstarts/adk.md) |
| [`adk/standalone/chain.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/adk/standalone/chain.py) | Google ADK | Pass an extractor's draft to a writer using ADK session state. | Dispatch note: Reserve two Gasket kit GX-42 units. | Run · Observe · Replay | B, B+ to replay · [Google ADK](../quickstarts/adk.md) |
| [`crewai/standalone/prompt.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/crewai/standalone/prompt.py) | CrewAI | Give a writer one repair request. | Order note: Gasket kit GX-42 is needed Friday. | Run · Observe | B · [CrewAI](../quickstarts/crewai.md) |
| [`crewai/standalone/chain.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/crewai/standalone/chain.py) | CrewAI | Pass an extraction task's output to a writer via task context. | Dispatch note: Reserve two Gasket kit GX-42 units. | Run · Observe · Replay | B, B+ to replay · [CrewAI](../quickstarts/crewai.md) |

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

Replay needs install path B+ and the [planner](../reference/glossary.md#planner). The [Plain Python quickstart](../quickstarts/python.md) walks through it.

### Museum lessons: prompt and chain

Every museum lesson prints the released answer, then a line that starts with `ContextPlay events:`. The event kinds differ by framework.

| File | Framework | What it teaches | Expected output | Can do | Setup | Lab |
| --- | --- | --- | --- | --- | --- | --- |
| [`python/prompt.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/python/prompt.py) | Plain Python | Call a [binding](../reference/glossary.md#binding) | Visitor information: Orbit opens at 10:30 in Hall B. | Run · Observe · Replay | B, C to compare · [Plain Python](../quickstarts/python.md) | [Plain Python lab](../labs/python.md) |
| [`python/chain.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/python/chain.py) | Plain Python | Pass a result | Visitor information: Orbit opens at 10:30 in Hall B. | Run · Observe · Replay | B, C to compare · [Plain Python](../quickstarts/python.md) | [Plain Python lab](../labs/python.md) |
| [`langgraph/prompt.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/langgraph/prompt.py) | LangGraph | Wrap a node | Visitor information: Orbit opens at 10:30 in Hall B. | Run · Observe · Replay | B, C to compare · [LangGraph](../quickstarts/langgraph.md) | [LangGraph lab](../labs/langgraph.md) |
| [`langgraph/chain.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/langgraph/chain.py) | LangGraph | Discover edges | Visitor information: Orbit opens at 10:30 in Hall B. | Run · Observe · Replay | B, C to compare · [LangGraph](../quickstarts/langgraph.md) | [LangGraph lab](../labs/langgraph.md) |
| [`langchain/prompt.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/langchain/prompt.py) | LangChain | Add middleware | Visitor information: Orbit opens at 10:30 in Hall B. | Run · Observe · Replay | B, C to compare · [LangChain](../quickstarts/langchain.md) | [LangChain lab](../labs/langchain.md) |
| [`langchain/chain.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/langchain/chain.py) | LangChain | Compose runnables | Visitor information: Orbit opens at 10:30 in Hall B. | Run · Observe · Replay | B, C to compare · [LangChain](../quickstarts/langchain.md) | [LangChain lab](../labs/langchain.md) |
| [`deepagents/prompt.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/deepagents/prompt.py) | Deep Agents | Observe a writer | Visitor information: Orbit opens at 10:30 in Hall B. | Run · Observe · Replay | B, C to compare · [Deep Agents](../quickstarts/deepagents.md) | [Deep Agents lab](../labs/deepagents.md) |
| [`deepagents/chain.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/deepagents/chain.py) | Deep Agents | Isolate histories | Visitor information: Orbit opens at 10:30 in Hall B. | Run · Observe · Replay | B, C to compare · [Deep Agents](../quickstarts/deepagents.md) | [Deep Agents lab](../labs/deepagents.md) |
| [`adk/prompt.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/adk/prompt.py) | Google ADK | Run an agent | Visitor information: Orbit opens at 10:30 in Hall B. | Run · Observe · Replay | B, C to compare · [Google ADK](../quickstarts/adk.md) | [Google ADK lab](../labs/adk.md) |
| [`adk/chain.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/adk/chain.py) | Google ADK | Pass session state | Visitor information: Orbit opens at 10:30 in Hall B. | Run · Observe · Replay | B, C to compare · [Google ADK](../quickstarts/adk.md) | [Google ADK lab](../labs/adk.md) |
| [`crewai/prompt.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/crewai/prompt.py) | CrewAI | Assign a task | Visitor information: Orbit opens at 10:30 in Hall B. | Run · Observe · Replay | B, C to compare · [CrewAI](../quickstarts/crewai.md) | [CrewAI lab](../labs/crewai.md) |
| [`crewai/chain.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/crewai/chain.py) | CrewAI | Supply task context | Visitor information: Orbit opens at 10:30 in Hall B. | Run · Observe · Replay | B, C to compare · [CrewAI](../quickstarts/crewai.md) | [CrewAI lab](../labs/crewai.md) |

### SDK starters

These are the smallest programs that compare a [baseline](../reference/glossary.md#baseline) with a [candidate](../reference/glossary.md#candidate). The Python starters need only `contextplay==0.1.0` and Python 3.11 or newer. `python/quickstart.py` lives in the examples checkout, and `tutorial.py` in this repository.

| File | Framework | What it teaches | Expected output | Can do | Setup |
| --- | --- | --- | --- | --- | --- |
| [`python/quickstart.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/python/quickstart.py) | Plain Python | Render an edited request, call a provider and compose two steps in an Experiment. | Today: Orbit opens at 10:30 in Hall B., then rejected before inference | Run · Replay | B · [Plain Python](../quickstarts/python.md) |
| [`tutorial.py`](../tutorial.py) | Plain Python | Try one edit in both scopes, then reject a changed saved input. | Today: Orbit opens at 10:30 in Hall B., then rejected before inference | Run · Replay | A · [First replay](../start/first-replay.md) |
| [`experiment.mjs`](../quickstarts/starters/experiment.mjs), based on the example in the [Node.js SDK README](https://github.com/contextplay-ai/contextplay/blob/main/sdk/typescript/README.md) | Node.js | Run one edit in both scopes with two plain functions. | Open at 06:40 → Close at 06:40 | Run · Replay | E · [Node.js](../quickstarts/node.md) |

## Intermediate

### Standalone scripts: tools

| File | Framework | What it teaches | Expected output | Can do | Setup |
| --- | --- | --- | --- | --- | --- |
| [`python/standalone/tools.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/python/standalone/tools.py) | Plain Python | A local manifest lookup supplies the destination for a routing label. | P-104 \| ROUTE TO Dock 7 | Run · Observe | B · [Plain Python](../quickstarts/python.md) |
| [`langgraph/standalone/tools.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/langgraph/standalone/tools.py) | LangGraph | The model requests `read_tide_board` and uses its returned reading. | North Pier: low tide at 06:40. | Run · Observe | B · [LangGraph](../quickstarts/langgraph.md) |
| [`langchain/standalone/tools.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/langchain/standalone/tools.py) | LangChain | The model requests `read_tide_board` and uses its returned reading. | North Pier: low tide at 06:40. | Run · Observe | B · [LangChain](../quickstarts/langchain.md) |
| [`deepagents/standalone/tools.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/deepagents/standalone/tools.py) | Deep Agents | The model requests `read_tide_board` and uses its returned reading. | North Pier: low tide at 06:40. | Run · Observe | B · [Deep Agents](../quickstarts/deepagents.md) |
| [`adk/standalone/tools.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/adk/standalone/tools.py) | Google ADK | Ask ADK to run `lookup_supplier` and use the returned stock record. | Stock note: Cedar Parts has 7 GX-42 kits and ships Thursday. | Run · Observe | B · [Google ADK](../quickstarts/adk.md) |
| [`crewai/standalone/tools.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/crewai/standalone/tools.py) | CrewAI | Issue a local `lookup_supplier` action through the CrewAI tool loop. | Stock note: Cedar Parts has 7 GX-42 kits and ships Thursday. | Run · Observe | B · [CrewAI](../quickstarts/crewai.md) |

### Museum lessons: tools

| File | Framework | What it teaches | Expected output | Can do | Setup | Lab |
| --- | --- | --- | --- | --- | --- | --- |
| [`python/tools.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/python/tools.py) | Plain Python | Observe a function | Visitor information: Orbit opens at 10:30 in Hall B. | Run · Observe · Replay | B, C to compare · [Plain Python](../quickstarts/python.md) | [Plain Python lab](../labs/python.md) |
| [`langgraph/tools.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/langgraph/tools.py) | LangGraph | Dispatch a ToolNode | Visitor information: Orbit opens at 10:30 in Hall B. | Run · Observe · Replay | B, C to compare · [LangGraph](../quickstarts/langgraph.md) | [LangGraph lab](../labs/langgraph.md) |
| [`langchain/tools.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/langchain/tools.py) | LangChain | Return a tool message | Visitor information: Orbit opens at 10:30 in Hall B. | Run · Observe · Replay | B, C to compare · [LangChain](../quickstarts/langchain.md) | [LangChain lab](../labs/langchain.md) |
| [`deepagents/tools.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/deepagents/tools.py) | Deep Agents | Record a source | Visitor information: Orbit opens at 10:30 in Hall B. | Run · Observe · Replay | B, C to compare · [Deep Agents](../quickstarts/deepagents.md) | [Deep Agents lab](../labs/deepagents.md) |
| [`adk/tools.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/adk/tools.py) | Google ADK | Call a function | Visitor information: Orbit opens at 10:30 in Hall B. | Run · Observe · Replay | B, C to compare · [Google ADK](../quickstarts/adk.md) | [Google ADK lab](../labs/adk.md) |
| [`crewai/tools.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/crewai/tools.py) | CrewAI | Enable a task tool | Visitor information: Orbit opens at 10:30 in Hall B. | Run · Observe · Replay | B, C to compare · [CrewAI](../quickstarts/crewai.md) | [CrewAI lab](../labs/crewai.md) |

## Advanced

### Standalone scripts: team

| File | Framework | What it teaches | Expected output | Can do | Setup |
| --- | --- | --- | --- | --- | --- |
| [`python/standalone/team.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/python/standalone/team.py) | Plain Python | The routing researcher passes the lookup result to the label writer. | P-104 \| DISPATCH TO Dock 7 | Run · Observe | B · [Plain Python](../quickstarts/python.md) |
| [`langgraph/standalone/team.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/langgraph/standalone/team.py) | LangGraph | The survey agent calls the tool and the dispatch agent receives its result. | Field dispatch for North Pier: low tide at 06:40. | Run · Observe | B · [LangGraph](../quickstarts/langgraph.md) |
| [`langchain/standalone/team.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/langchain/standalone/team.py) | LangChain | The survey agent calls the tool and the dispatch agent receives its result. | Field dispatch for North Pier: low tide at 06:40. | Run · Observe | B · [LangChain](../quickstarts/langchain.md) |
| [`deepagents/standalone/team.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/deepagents/standalone/team.py) | Deep Agents | The survey agent calls the tool and the dispatch agent receives its result. | Field dispatch for North Pier: low tide at 06:40. | Run · Observe | B · [Deep Agents](../quickstarts/deepagents.md) |
| [`adk/standalone/team.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/adk/standalone/team.py) | Google ADK | Give tool access to a researcher and pass the findings to a writer. | Buyer brief: Cedar Parts has 7 GX-42 kits and ships Thursday. Reserve two kits today. | Run · Observe | B · [Google ADK](../quickstarts/adk.md) |
| [`crewai/standalone/team.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/crewai/standalone/team.py) | CrewAI | Give tool access to a researcher and pass the findings to a writer. | Buyer brief: Cedar Parts has 7 GX-42 kits and ships Thursday. Reserve two kits today. | Run · Observe | B · [CrewAI](../quickstarts/crewai.md) |

### Museum lessons: team

| File | Framework | What it teaches | Expected output | Can do | Setup | Lab |
| --- | --- | --- | --- | --- | --- | --- |
| [`python/team.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/python/team.py) | Plain Python | Split roles | Visitor information: Orbit opens at 10:30 in Hall B. | Run · Observe · Replay | B, C to compare · [Plain Python](../quickstarts/python.md) | [Plain Python lab](../labs/python.md) |
| [`langgraph/team.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/langgraph/team.py) | LangGraph | Fork subgraph output | Visitor information: Orbit opens at 10:30 in Hall B. | Run · Observe · Replay | B, C to compare · [LangGraph](../quickstarts/langgraph.md) | [LangGraph lab](../labs/langgraph.md) |
| [`langchain/team.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/langchain/team.py) | LangChain | Expose an agent as a tool | Visitor information: Orbit opens at 10:30 in Hall B. | Run · Observe · Replay | B, C to compare · [LangChain](../quickstarts/langchain.md) | [LangChain lab](../labs/langchain.md) |
| [`deepagents/team.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/deepagents/team.py) | Deep Agents | Delegate a task | Visitor information: Orbit opens at 10:30 in Hall B. | Run · Observe · Replay | B, C to compare · [Deep Agents](../quickstarts/deepagents.md) | [Deep Agents lab](../labs/deepagents.md) |
| [`adk/team.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/adk/team.py) | Google ADK | Sequence agents | Visitor information: Orbit opens at 10:30 in Hall B. | Run · Observe · Replay | B, C to compare · [Google ADK](../quickstarts/adk.md) | [Google ADK lab](../labs/adk.md) |
| [`crewai/team.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/crewai/team.py) | CrewAI | Build a crew | Visitor information: Orbit opens at 10:30 in Hall B. | Run · Observe · Replay | B, C to compare · [CrewAI](../quickstarts/crewai.md) | [CrewAI lab](../labs/crewai.md) |

### Go observation

Observe: yes. Edit and replay locally: no. Each Go lesson writes one JSON object with `lesson`, `answer`, `catalog_reads`, `messages_staged` and `events`. Pass the lesson name as the last argument.

| File and lesson | What the lesson observes | Expected answer | Can do | Setup |
| --- | --- | --- | --- | --- |
| [`go/main.go`](https://github.com/contextplay-ai/contextplay-examples/blob/main/go/main.go) `prompt` | Answer from a supplied fact | Today: Orbit opens at 10:30 in Hall B. | Run · Observe | F · [Go](../quickstarts/go.md) |
| [`go/main.go`](https://github.com/contextplay-ai/contextplay-examples/blob/main/go/main.go) `chain` | Research from a supplied fact, then answer | Today: Orbit opens at 10:30 in Hall B. | Run · Observe | F · [Go](../quickstarts/go.md) |
| [`go/main.go`](https://github.com/contextplay-ai/contextplay-examples/blob/main/go/main.go) `tools` | Read the catalog, then answer | Today: Orbit opens at 10:30 in Hall B. | Run · Observe | F · [Go](../quickstarts/go.md) |
| [`go/main.go`](https://github.com/contextplay-ai/contextplay-examples/blob/main/go/main.go) `team` | A researcher reads the catalog and researches. A guide answers and stages one message for preview. | Today: Orbit opens at 10:30 in Hall B. | Run · Observe | F · [Go](../quickstarts/go.md) |

### Java observation

Observe: yes. Edit and replay locally: no. The lessons mirror the Go set. There is no published JAR: you build the client from a core checkout, which needs JDK 25 or newer, Git, uv, Python 3.13 and `gofmt` from Go 1.22 or newer. The [Java quickstart](../quickstarts/java.md) lists why.

**Not verified here.** The test machine has JDK 21, and the Java examples need JDK 25 or newer.

| File and lesson | What the lesson observes | Expected answer | Can do | Setup |
| --- | --- | --- | --- | --- |
| [`jvm/Museum.java`](https://github.com/contextplay-ai/contextplay-examples/blob/main/jvm/Museum.java) `prompt` | Model callback `answer` | Today: Orbit opens at 10:30 in Hall B. | Run · Observe | F · [Java](../quickstarts/java.md) |
| [`jvm/Museum.java`](https://github.com/contextplay-ai/contextplay-examples/blob/main/jvm/Museum.java) `chain` | Model callbacks `research`, `answer` | Today: Orbit opens at 10:30 in Hall B. | Run · Observe | F · [Java](../quickstarts/java.md) |
| [`jvm/Museum.java`](https://github.com/contextplay-ai/contextplay-examples/blob/main/jvm/Museum.java) `tools` | Model callback `answer` after one catalog read | Today: Orbit opens at 10:30 in Hall B. | Run · Observe | F · [Java](../quickstarts/java.md) |
| [`jvm/Museum.java`](https://github.com/contextplay-ai/contextplay-examples/blob/main/jvm/Museum.java) `team` | `research`, `answer` under separate agents, one staged message | Today: Orbit opens at 10:30 in Hall B. | Run · Observe | F · [Java](../quickstarts/java.md) |

### Streaming

Each stream example takes a mode as its last argument. Start with `complete`, then try `gap`, which ends `incomplete`. The [streaming guide](https://github.com/contextplay-ai/contextplay-examples/blob/main/streaming/README.md) lists every mode.

**Not verified here.** The Node.js stream needs the SDK built from a core checkout, and the Java stream needs JDK 25.

| File | Framework | What it teaches | Result for `complete` | Can do | Setup |
| --- | --- | --- | --- | --- | --- |
| [`streaming/push.py`](https://github.com/contextplay-ai/contextplay-examples/blob/main/streaming/push.py) | Plain Python | Count callback delivery, then compare a sequence gap, early stop, cancellation and retry. | complete | Run · Observe | B · [Plain Python](../quickstarts/python.md) |
| [`streaming/push.mjs`](https://github.com/contextplay-ai/contextplay-examples/blob/main/streaming/push.mjs) | Node.js | The same callback stream with the Node.js SDK built from source. | complete | Run · Observe | core checkout · [Node.js](../quickstarts/node.md) |
| [`go/stream/main.go`](https://github.com/contextplay-ai/contextplay-examples/blob/main/go/stream/main.go) | Go | Pass native chunks through one model callback and check pull and close counts. | complete | Run · Observe | F · [Go](../quickstarts/go.md) |
| [`jvm/stream/StreamMuseum.java`](https://github.com/contextplay-ai/contextplay-examples/blob/main/jvm/stream/StreamMuseum.java) | Java | Wrap one provider stream in the answer callback and keep native chunks intact. | complete | Run · Observe | F · [Java](../quickstarts/java.md) |

## Run one now

From the root of a `contextplay-examples` checkout, run the Plain Python team. It uses only the standard library, so any Python from 3.11 up runs it. Observing it later needs CPython 3.12 or newer, as the [version table](../start/before-you-begin.md#versions) says.

```sh
python3 -I python/standalone/team.py
```

It prints **P-104 | DISPATCH TO Dock 7**. The routing researcher looked up the destination and the label writer used it. Nothing was observed or replayed. The [Plain Python quickstart](../quickstarts/python.md) adds both.

## Where the rows come from

Every row above comes from [catalog.yaml](catalog.yaml), a machine-readable copy of this page. The repository checks compare it with the example checkouts: each path exists, each expected string appears in its source, and each rating follows the table above. They also run every example that needs no framework.

**Limit.** A passing check shows that each file prints its expected line on the test machine. It says nothing about model quality or production use.

[Fixture map](fixtures.md) · [Quickstarts](../quickstarts/README.md) · [Playbook](../playbook/README.md) · [Troubleshooting](../reference/troubleshooting.md)

## License

[Apache License 2.0](../LICENSE) · [Notices](../NOTICE)
