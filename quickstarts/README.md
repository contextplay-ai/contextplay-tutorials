<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../brand/lockup-reverse.svg">
    <img src="../brand/lockup.svg" width="248" alt="ContextPlay">
  </picture>
</p>

# Pick your framework

Each quickstart takes one small example in your framework, runs it unchanged, then tries one edit to one call without touching the source.

[Start here](../start/README.md) · [Quickstarts](README.md) · [Playbook](../playbook/README.md) · [Glossary](../reference/glossary.md)

Every example uses synthetic data and a deterministic offline model. No server, account or model key. Installs use the network once. If you have not run a replay yet, do [your first replay](../start/first-replay.md) first. It needs only Git and Python.

## Choose a quickstart

**Run** executes the example unchanged. **Observe** records which calls ran, without their text. **Replay** runs an edited call in [prompt scope](../reference/glossary.md#prompt-scope) and [workflow scope](../reference/glossary.md#workflow-scope) and compares both answers.

| Quickstart | [Example story](../gallery/fixtures.md) | Run | Observe | Replay | Needs | Time |
| --- | --- | --- | --- | --- | --- | ---: |
| [Plain Python](python.md) | Parcel label | Yes | Yes | Yes | Python 3.13, uv, Rust | 15 min |
| [LangGraph](langgraph.md) | Tide board gate | Yes | Yes | Yes | Python 3.13, uv, Rust | 20 min |
| [LangChain](langchain.md) | Tide board gate | Yes | Yes | Yes | Python 3.13, uv, Rust | 20 min |
| [Deep Agents](deepagents.md) | Tide board gate | Yes | Yes | Yes | Python 3.13, uv, Rust | 20 min |
| [Google ADK](adk.md) | Inventory dispatch | Yes | Yes | Yes | Python 3.13, uv, Rust, own environment | 20 min |
| [CrewAI](crewai.md) | Inventory dispatch | Yes | Yes | Yes | Python 3.13 only, uv, Rust, own environment | 20 min |
| [Node.js](node.md) | Tide board gate | Yes | Not covered | Yes, plain functions | Node.js 20+ | 10 min |
| [Go](go.md) | Museum answer | Yes | Yes | No | Go 1.22+, core checkout | 15 min |
| [Java](java.md) | Museum answer | Yes, not run by the authors | Yes, not run by the authors | No | JDK 25+, Git, uv with Python 3.13, `gofmt` from Go 1.22+, core checkout | 20 min |

The six Python quickstarts use a clone of the [examples repository](https://github.com/contextplay-ai/contextplay-examples), the SDK from PyPI and the planner from crates.io. Give each framework its own environment. Google ADK and CrewAI must not share one. The [version table](../start/before-you-begin.md#versions) lists every version once.

Node.js has no framework adapters. You pass plain functions to `Experiment`. Go and Java record observations and talk to a remote service. Editing and replay happen in the Python or Node.js SDK.

## The five steps

![Five steps in the six Python quickstarts: run it unchanged, observe the same file, edit one call in prompt scope, run the full workflow with the same edit, and add the hook to your own app.](../brand/quickstart-steps.svg)

| Step | What you get |
| ---: | --- |
| 1. Run it unchanged | The example's own answer |
| 2. Observe the same file | The same answer plus a count of the calls that ran |
| 3. Change the context for one call | Baseline and candidate answers in prompt scope |
| 4. Run the full workflow | The same edit in workflow scope, with the upstream call |
| 5. Add this to your own app | The one hook for your framework, run once |

Node.js runs steps 3 and 4 with plain functions and has no observe step. Go and Java run steps 1 and 2, then say where editing happens instead.

The Java page was not run end to end by the authors, whose test machine has JDK 21. Its commands and expected values come from the [JVM museum README](https://github.com/contextplay-ai/contextplay-examples/blob/main/jvm/README.md).

## Before you pick

- The quickstarts edit one call in a two-call chain. Larger graphs and teams can be observed. Replaying them needs explicit integration.
- A matching answer on a fixture says nothing about model quality or production capacity.
- The launchers run trusted, reviewed, offline scripts. They provide process separation, not an OS sandbox.

When a command fails, check [Troubleshooting](../reference/troubleshooting.md). Words like arm, digest and scope are in the [Glossary](../reference/glossary.md).

## License

[Apache License 2.0](../LICENSE) · [Notices](../NOTICE)
