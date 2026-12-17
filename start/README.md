<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../brand/lockup-reverse.svg">
    <img src="../brand/lockup.svg" width="248" alt="ContextPlay">
  </picture>
</p>

# Start here

**Change the context. Keep the code.** ContextPlay lets you change the context of one model call, such as its user prompt, system prompt or instruction, without editing application code. Then it shows the original answer beside the edited one.

[Start here](README.md) · [Quickstarts](../quickstarts/README.md) · [Playbook](../playbook/README.md) · [Glossary](../reference/glossary.md)

Every stage runs on your machine with synthetic data. No server, account or model key. Stages 0 to 2 need only Git and Python 3.11 or newer.

## What does ContextPlay do?

A visitor asks when Orbit opens. A research step finds the time and hands it to an answer step. The answer starts with "Visitor information:". You want it to start with "Today:". Can you try that wording without touching the code that calls the model?

You make one [edit](../reference/glossary.md#edit) and choose a [scope](../reference/glossary.md#scope):

- [Prompt scope](../reference/glossary.md#prompt-scope) runs only the answer step, with an input you supply.
- [Workflow scope](../reference/glossary.md#workflow-scope) starts at the workflow entry. Research runs first, then the answer step.

Each run can have two [arms](../reference/glossary.md#arm), the two sides of a comparison. The [baseline](../reference/glossary.md#baseline) uses the [release](../reference/glossary.md#release), the context you approved earlier. The [candidate](../reference/glossary.md#candidate) uses your [draft](../reference/glossary.md#draft). The release stays fixed while you compare.

## The learning path

![Six stages in order: before you begin, first replay, read the report, pick your framework, playbook and what next, with the gallery, glossary, troubleshooting and FAQ one click away.](../brand/learning-path.svg)

The last column names the install path each stage uses. [Before you begin](before-you-begin.md#choose-an-install-path) explains the letters.

| Stage | Page | You will | Time | Install path |
| --- | --- | --- | ---: | --- |
| 0 | [Before you begin](before-you-begin.md) | Know what to install and check it | 5 min | A |
| 1 | [First replay](first-replay.md) | See baseline and candidate for one edit in both scopes | 10 min | A |
| 2 | [Read the report](read-the-report.md) | Find the four fields that matter | 10 min | A |
| 3 | [Quickstarts](../quickstarts/README.md) | Run, observe and edit one call in your framework | 15 to 20 min | B, B+, E or F |
| 4 | [Playbook](../playbook/README.md) | Follow a repeatable procedure for a real change | 60 to 90 min | B+ and D |
| 5 | [What next](../reference/what-next.md) | Choose a route onward | 5 min | none |

## Choose your route

| If you | Start with |
| --- | --- |
| Have Python and 10 minutes | [First replay](first-replay.md) |
| Already use LangGraph, LangChain, Deep Agents, Google ADK or CrewAI | [Quickstarts](../quickstarts/README.md) |
| Write Node.js | [Node.js quickstart](../quickstarts/node.md) |
| Write Go or Java | [Go](../quickstarts/go.md) or [Java](../quickstarts/java.md). Both support [observation](../reference/glossary.md#observation) only. Java also needs JDK 25, uv, Python 3.13 and `gofmt` to build its client from a core checkout. |
| Want to see every example | [Gallery](../gallery/README.md) |
| Want the browser Studio | [Take it to the Studio](../playbook/06-studio.md) |
| Hit an error | [Troubleshooting](../reference/troubleshooting.md) |

## Always one click away

[Glossary](../reference/glossary.md) · [Troubleshooting](../reference/troubleshooting.md) · [FAQ](../reference/faq.md) · [Gallery](../gallery/README.md)

## License

[Apache License 2.0](../LICENSE) · [Notices](../NOTICE)
