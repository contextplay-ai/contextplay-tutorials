# FAQ

**Reference** · 10 questions · two minutes each

Short answers to the questions most people ask on their first day. Each answer links to the page that shows it running.

## Do I need a model key?

Not for the first replay or the labs. They use a stand-in for the model that runs on your machine. The [quickstarts](../quickstarts/README.md), the apps in the [example gallery](../gallery/README.md) and plays 1 to 5 of the [playbook](../playbook/README.md) call a real model, so they need your own key. [Play 6](../playbook/06-studio.md) shows ContextPlay in the browser and needs none. ContextPlay itself needs no key, account or server. It calls the model function you supply, so the key stays with your code.

See it run: [First replay](../start/first-replay.md).

## Does ContextPlay send my data anywhere?

Not by itself. After the installs, the first replay and the labs run offline on synthetic data. The quickstarts, the gallery apps and plays 1 to 5 send their requests to Claude or OpenAI, because their own code calls that provider.

- The SDK runs both [arms](glossary.md#arm) in your process and returns the report to you.
- [Observation](glossary.md#observation) records metadata only: which graph, agent, model and tool entries ran. It keeps no prompt text, tool results or responses. The observer's optional collector accepts loopback addresses only.
- `contextplay serve` listens on `127.0.0.1:8417` and stores runs in a local SQLite file.
- A local model through the Ollama profile is off by default and needs an operator to enable it.

**Limit.** The replay launcher blocks common network and process calls and removes inherited credentials, but it provides process separation, not an OS sandbox. Run only reviewed, offline scripts.

## What is the difference between observe and replay?

[Observation](glossary.md#observation) watches a normal run and records which calls happened. The answer is identical with and without it. [Replay](glossary.md#replay) runs a call again with your [edit](glossary.md#edit), which needs approved inputs and a way to rebuild the call. Observation alone never grants replay.

![Observation runs the app as it is and records only metadata. Replay needs an approved input and a reconstructable call before it runs the edited call and returns a baseline and a candidate.](../brand/observe-vs-replay.svg)

See it run: [Record which calls ran](https://contextplay-ai.github.io/contextplay/docs/handbook/observe.html) observes a small app, and [play 2](../playbook/02-edit-one-call.md) replays one call.

## Which scope should I try first?

Start with [prompt scope](glossary.md#prompt-scope). It runs one call per arm with a fixed input, so the only difference between the answers is your edit. Then run [workflow scope](glossary.md#workflow-scope) to see whether the steps before it still give that call the same input. Either order produces the same results. The Studio adds two more scopes, described in [What next](what-next.md#the-studio).

## Why is the digest the same in both scopes?

Because the edited call received the same request. When upstream steps produce the same [handoff](glossary.md#handoff) that prompt scope supplied, the request that reaches the answer step is the same, so its [digest](glossary.md#digest) matches. The baseline and candidate digests differ, because the edit changes the request. An experiment never changes the release, so the baseline's `release` digest is the same in every run. In the SDK's report the candidate has another one, because it includes your edit.

**Limit.** A matching digest shows that the answer step received the same request. It says nothing about model quality.

## What does "release" mean here?

The [release](glossary.md#release) is the approved context your application uses today. An experiment never changes it. The [baseline](glossary.md#baseline) runs the release, and the [candidate](glossary.md#candidate) runs your [draft](glossary.md#draft). Turning a draft into the release is a separate step with its own review, described in [What next](what-next.md#review-and-release).

## Can I use it with my framework?

| You use | What works today | Start with |
| --- | --- | --- |
| Plain Python | Observe, edit and replay | [Plain Python](../quickstarts/python.md) |
| LangGraph, LangChain, Deep Agents | Observe, edit and replay | [LangGraph](../quickstarts/langgraph.md), [LangChain](../quickstarts/langchain.md), [Deep Agents](../quickstarts/deepagents.md) |
| Google ADK, CrewAI | Observe, edit and replay, each in its own environment | [Google ADK](../quickstarts/adk.md), [CrewAI](../quickstarts/crewai.md) |
| Node.js | Edit and replay with plain functions. No framework adapters. | [Node.js](../quickstarts/node.md) |
| Go, Java | Observe only. No local edit and replay. | [Go](../quickstarts/go.md), [Java](../quickstarts/java.md) |

Another Python framework works with the SDK when your code sends each model call through the `invoke(step, inputs)` callback of an `Experiment`. Other agent graphs start with observation and need explicit replay integration.

## Can I use Windows?

Not yet as a tested path. These pages were checked on macOS. Studio and the command line support Linux and macOS. See [Windows](troubleshooting.md#windows).

## Why did a replay fail with a one-line message?

That line comes from the replay launcher, a separate command. It prints the same line for every refusal and never retries. The usual cause is a missing planner. See [Experiment refused](troubleshooting.md#experiment-refused). In a quickstart, a failed replay stops with an error that names the cause, such as `unknown step or field`.

## Can I use this in production?

Version 0.1.0 is meant for trusted synthetic workloads. Customer data, untrusted code and paid team releases need separate qualification. The authenticated team service is a pilot. A passing example says nothing about production capacity or model quality.

## Next

[Glossary](glossary.md) · [Troubleshooting](troubleshooting.md) · [What next](what-next.md)
