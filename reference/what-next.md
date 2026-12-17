# What next

**Reference** · 5 routes · 5 minutes to choose

You have run one edit in both scopes and read the report. Pick the route that matches your next question. Each route says what it needs, where to start and what it does not cover yet.

| Your next question | Route | Needs |
| --- | --- | --- |
| How does this look in a browser? | [The Studio](#the-studio) | Rust 1.89+, Python 3.11+, Linux or macOS |
| How does each framework hand data to the writer? | [Framework labs](#framework-labs) | Git, uv, CPython 3.13, a core checkout at the pinned revision |
| Can I try this on my own workflow? | [Your own app](#your-own-app) | The SDK and your framework |
| How does a draft become the release? | [Review and release](#review-and-release) | The Studio or the CLI |
| Can my team share experiments? | [Team pilot](#team-pilot) | PostgreSQL, a source checkout |

## The Studio

The Studio is the local browser workbench that ships with the `contextplay` command. It shows the same ideas you met here: a selected call, an edit, two arms and a trace of what ran. It also adds two scopes between prompt and workflow. Agent scope runs the selected call together with the rest of its agent, such as Analyze then verify. Downstream scope also runs the calls that use its answer, such as Writing and Editing.

![A ladder of four scopes for the Research assistant example: prompt runs one call per arm, agent two, downstream four and workflow eight.](../brand/scope-ladder.svg)

Start with [Take it to the Studio](../playbook/06-studio.md), which runs `init`, `replay` and `serve` on the slides example. Then follow the [Research walkthrough](https://github.com/contextplay-ai/contextplay-docs/blob/main/platform-workbench.md) and the [Slides walkthrough](https://github.com/contextplay-ai/contextplay-docs/blob/main/workbench.md).

**Limit.** The Studio installed with Cargo is the 0.1.0 release. The current walkthroughs describe the [workbench from source](https://github.com/contextplay-ai/contextplay-docs/blob/main/install.md#run-the-current-workbench-from-source), so some screens differ. Keep either one on trusted synthetic workloads.

## Framework labs

The six labs in this repository follow the museum lesson through each framework's own runtime: a function handoff, a subgraph, a chain, delegated research, an agent session or a task context. Each one runs both scopes on a core checkout pinned in [core.ref](../core.ref). Set it up once with [Set up the pinned core](../README.md#set-up-the-pinned-core), then open the [Plain Python lab](../labs/python.md) or the lab for your framework from the [tutorials README](../README.md#2-follow-a-framework-lab).

**Limit.** The labs use module names that exist only at the pinned revision. On core `main` they fail with [No module named examples](troubleshooting.md#no-module-named-examples).

## Your own app

Run your unchanged application first. Then add [observation](glossary.md#observation) to find the call that owns the wording, and only then wire up replay.

1. Install only what you use. The base Python package needs no framework. See [Install only the Python integration you use](https://github.com/contextplay-ai/contextplay-docs/blob/main/python-install.md).
2. Find your framework's hook in the [examples hook table](https://github.com/contextplay-ai/contextplay-examples/blob/main/README.md#add-contextplay-to-an-existing-app): `observer.observed`, middleware, `Callbacks` or a scoped `Listener`.
3. For edit and replay in Python, send each model call through `invoke(step, inputs)` inside an `Experiment`. The [comparison harness](https://github.com/contextplay-ai/contextplay-examples/blob/main/lab/experiment.py) shows the boundaries to keep.
4. Check your installed framework before you trust a run. The [Python startup checks](https://github.com/contextplay-ai/contextplay-docs/blob/main/adapter-startup.md) refuse a missing package or a version you did not pin.

The playbook walks through the same order on the tide example, starting at [Find the call that owns the wording](../playbook/01-find-the-call.md).

**Limit.** The replay launcher accepts your own script only when it has the same three-function shape as the standalone chains. Other agent graphs start with observation and need explicit replay integration. Go and Java observe only.

## Review and release

A good candidate is not yet a release. Before anyone changes the [release](glossary.md#release), record what you compared and why. [Decide: keep, revise or drop](../playbook/05-decide.md) gives you a one-page decision record built from report fields.

From there, the core README row [Can we ship it?](https://github.com/contextplay-ai/contextplay/blob/main/README.md#what-changed-the-answer) points to the next steps: evaluate the candidate on held-out cases, review the evidence, then promote the approved version. In the terminal, `contextplay --help` lists the `draft`, `evaluate`, `promote` and `rollback` commands, and the [CLI walkthrough](https://github.com/contextplay-ai/contextplay-docs/blob/main/platform-cli.md) shows the developer workflow around them.

**Limit.** Promotion needs separate review. A passing example says nothing about model quality on your own data.

## Team pilot

The team service shares registered workflows, experiments and Slides Studio between authenticated users. It needs a dedicated PostgreSQL database, a private volume shared by the service and worker, and a key per tenant. Start single-user work in local mode first.

Read the [team pilot guide](https://github.com/contextplay-ai/contextplay-docs/blob/main/team.md), then the [governed releases guide](https://github.com/contextplay-ai/contextplay-docs/blob/main/governance.md) for reviewer roles, and the [deployment guide](https://github.com/contextplay-ai/contextplay-docs/blob/main/deployment.md) before you share anything.

**Limit.** The authenticated team service is a pilot. Production capacity and model quality need separate testing. Customer data, untrusted code and paid team releases need separate qualification.

## Want a real model?

Every program page uses synthetic models on purpose. When you are ready to try free-form instructions with a model installed on your own machine, read the [opt-in local model experiment](https://github.com/contextplay-ai/contextplay-docs/blob/main/adapters.md#opt-in-local-model-experiment). An operator must enable it in the config first.

## Next

[Playbook](../playbook/README.md) · [Glossary](glossary.md) · [FAQ](faq.md)
