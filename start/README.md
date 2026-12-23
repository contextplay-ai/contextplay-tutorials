<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../brand/lockup-reverse.svg">
    <img src="../brand/lockup.svg" width="248" alt="ContextPlay">
  </picture>
</p>

# Start here

**Change the context. Keep the code.** ContextPlay runs your app with one instruction changed and shows the old and the new answer side by side. You connect your app once, with [four small changes](https://contextplay-ai.github.io/contextplay/docs/handbook/your-own-app.html). After that, you try a new wording without rewriting your app.

[Start here](README.md) · [Quickstarts](../quickstarts/README.md) · [Playbook](../playbook/README.md) · [Glossary](../reference/glossary.md)

## Your first step

Do [your first replay](first-replay.md). It takes 10 minutes and runs on your own machine. You need Git and Python 3.11 or later: [Before you begin](before-you-begin.md) checks both. No account, server or model key.

Then [make your own edit](make-your-own-edit.md) and [read every field of the report](full-report.md), 15 minutes together. To look before you install, try the same edit [in your browser](https://contextplay-ai.github.io/contextplay/docs/).

## The idea in one example

A visitor asks a museum help desk when Orbit opens. A research step finds the time, and an answer step writes the reply. The reply starts with "Visitor information:". You want it to start with "Today:".

| Version | What it uses | Answer |
| --- | --- | --- |
| [Baseline](../reference/glossary.md#baseline) | The instruction the app has today | `Visitor information: Orbit opens at 10:30 in Hall B.` |
| [Candidate](../reference/glossary.md#candidate) | Your [edit](../reference/glossary.md#edit) | `Today: Orbit opens at 10:30 in Hall B.` |

You choose how much of the app runs. [Prompt scope](../reference/glossary.md#prompt-scope) repeats the answer step alone, with an input you saved. [Workflow scope](../reference/glossary.md#workflow-scope) runs the whole app, research included.

## Two ways to use it

| You want to | Use | Start at |
| --- | --- | --- |
| Compare an edit inside your own Python or Node.js app | The SDK | [Pick your framework](../quickstarts/README.md) |
| Keep edits, test them on many cases and release one | The command line and Studio, a web page on your machine | [Take it to Studio](../playbook/06-studio.md) |

Both work on your machine. Go and Java apps can record which calls ran, but not edit and replay them.

## What ContextPlay does not do

- It does not judge whether an answer is good. You read the two answers, or you write checks for them.
- It does not replay a call from an [observation](../reference/glossary.md#observation), which records which calls ran and never their text. A replay needs inputs that you approve.
- It does not predict how a real model will answer. The first replay uses a stand-in for the model. The quickstarts, the gallery apps and plays 1 to 5 call a real one.

[Every field of the report](full-report.md) · [Troubleshooting](../reference/troubleshooting.md) · [FAQ](../reference/faq.md) · [What next](../reference/what-next.md)

## License

[Apache License 2.0](../LICENSE) · [Notices](../NOTICE)
