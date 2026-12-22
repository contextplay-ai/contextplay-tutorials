<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../brand/lockup-reverse.svg">
    <img src="../brand/lockup.svg" width="248" alt="ContextPlay">
  </picture>
</p>

# Start here

**Change the context. Keep the code.** ContextPlay lets you change the context of one model call, such as its user prompt, system prompt or instruction, without editing application code. Then it shows the original answer beside the edited one.

[Start here](README.md) · [Quickstarts](../quickstarts/README.md) · [Playbook](../playbook/README.md) · [Glossary](../reference/glossary.md)

Every stage uses synthetic data. No server, account or model key. Stage 1 runs in your browser with nothing to install. Stages 2 to 6 run on your machine and need only Git and Python 3.11 or newer.

## What does ContextPlay do?

A visitor asks when Orbit opens. A research step finds the time and hands it to an answer step. The answer starts with "Visitor information:". You want it to start with "Today:". Can you try that wording without touching the code that calls the model?

You make one [edit](../reference/glossary.md#edit) and choose a [scope](../reference/glossary.md#scope):

- [Prompt scope](../reference/glossary.md#prompt-scope) runs only the answer step, with an input you supply.
- [Workflow scope](../reference/glossary.md#workflow-scope) starts at the workflow entry. Research runs first, then the answer step.

Each run can have two [arms](../reference/glossary.md#arm), the two sides of a comparison. The [baseline](../reference/glossary.md#baseline) uses the [release](../reference/glossary.md#release), the context you approved earlier. The [candidate](../reference/glossary.md#candidate) uses your [draft](../reference/glossary.md#draft). The release stays fixed while you compare. In prompt scope, the two arms of the museum edit return this:

| Arm | What it uses | Answer |
| --- | --- | --- |
| Baseline | The instruction the app has today | `Visitor information: Orbit opens at 10:30 in Hall B.` |
| Candidate | Your edit | `Today: Orbit opens at 10:30 in Hall B.` |

The work has four moves. Your application code stays as it is.

1. Observe the app as it runs, to see which calls it makes.
2. Write an edit: one change to the context of one call.
3. Replay that call with the edit applied.
4. Read the original answer beside the new one.

The first stages cover moves 2 to 4 with inputs you supply. Observation comes in at the quickstarts.

## What ContextPlay does not do

- It does not judge whether an answer is good. You read the two answers, or you write checks for them.
- Observation does not make a call replayable by itself. Replay needs inputs that you approve.
- The stand-in model in the examples says nothing about how a real model will answer. [Use a real model](https://contextplay-ai.github.io/contextplay/docs/handbook/example-real-models.html) covers that step.

## The learning path

![Nine stages in order: lesson 1 in your browser, before you begin, first replay, read the report, make your own edit, every field of the report, pick your framework, playbook and what next, with the gallery, glossary, troubleshooting and FAQ one click away.](../brand/learning-path.svg)

The last column names the install path each stage uses. [Before you begin](before-you-begin.md#choose-an-install-path) explains the letters.

| Stage | Page | You will | Time | Install path |
| --- | --- | --- | ---: | --- |
| 1 | [Lesson 1 in your browser](https://contextplay-ai.github.io/contextplay/docs/) | Edit the museum answer instruction and see both answers | 5 min | Nothing to install |
| 2 | [Before you begin](before-you-begin.md) | Know what to install and check it | 5 min | A |
| 3 | [First replay](first-replay.md) | See baseline and candidate for one edit in both scopes | 10 min | A |
| 4 | [Read the report](read-the-report.md) | Find the four fields that matter | 10 min | A |
| 5 | [Make your own edit](make-your-own-edit.md) | Read the four parts of the app and try your own wording | 5 min | A |
| 6 | [Every field of the report](full-report.md) | Read each field the SDK returns, in both scopes | 10 min | A |
| 7 | [Quickstarts](../quickstarts/README.md) | Run, observe and edit one call in your framework | 15 to 20 min | B, B+, E or F |
| 8 | [Playbook](../playbook/README.md) | Follow a repeatable procedure for a real change | 60 to 90 min | B+ and D |
| 9 | [What next](../reference/what-next.md) | Choose a route onward | 5 min | none |

## Choose your route

| If you | Start with |
| --- | --- |
| Have a browser and 5 minutes | [Lesson 1 in your browser](https://contextplay-ai.github.io/contextplay/docs/) |
| Have Python and 10 minutes | [First replay](first-replay.md) |
| Already use LangGraph, LangChain, Deep Agents, Google ADK or CrewAI | [Quickstarts](../quickstarts/README.md) |
| Write Node.js | [Node.js quickstart](../quickstarts/node.md) |
| Write Go or Java | [Go](../quickstarts/go.md) or [Java](../quickstarts/java.md). Both support [observation](../reference/glossary.md#observation) only. Java also needs JDK 25, uv, Python 3.13 and `gofmt` to build its client from a core checkout. |
| Want to see every example | [Gallery](../gallery/README.md) |
| Want the browser Studio | [Take it to the Studio](../playbook/06-studio.md) |
| Hit an error | [Troubleshooting](../reference/troubleshooting.md) |

## Two ways to use it

| You want to | Use | Start at |
| --- | --- | --- |
| Compare an edit inside your own Python or Node.js app | The SDK | [First replay](first-replay.md) or the [Node.js quickstart](../quickstarts/node.md) |
| Keep edits, test them on many cases and release one | The CLI and the browser Studio | [Take it to the Studio](../playbook/06-studio.md) |

Both work on your machine.

## Always one click away

[Glossary](../reference/glossary.md) · [Troubleshooting](../reference/troubleshooting.md) · [FAQ](../reference/faq.md) · [Gallery](../gallery/README.md)

## License

[Apache License 2.0](../LICENSE) · [Notices](../NOTICE)
