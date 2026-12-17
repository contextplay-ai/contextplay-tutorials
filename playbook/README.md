<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../brand/lockup-reverse.svg">
    <img src="../brand/lockup.svg" width="248" alt="ContextPlay">
  </picture>
</p>

# Playbook

[Start here](../start/README.md) · [Quickstarts](../quickstarts/README.md) · [Playbook](README.md) · [Glossary](../reference/glossary.md)

A tide board says **North Pier low tide at 06:40**. The survey team used to open the gate at low tide. Now they want to close it. Which call writes that sentence, does the new wording hold when the whole workflow runs, and what do you write down before anyone releases it?

The playbook answers those questions in six plays. Each play is a short walkthrough with a goal, steps, an expected-result table and one decision to record. Plays 1 to 4 use the LangGraph tide fixture from the [examples repository](https://github.com/contextplay-ai/contextplay-examples). Play 6 uses the slide title from the Studio. Everything runs on your machine with synthetic data. No server, account or model key. Only the installs below use the network.

![Find the call, edit one call, run the workflow, then decide. Revise loops back to the edit. Keep or drop ends in a decision record. The Studio shows the same loop in a browser.](../brand/playbook-loop.svg)

## The six plays

| Play | Title | You finish with | Fixture | Time |
| ---: | --- | --- | --- | ---: |
| 1 | [Find the call that owns the wording](01-find-the-call.md) | The step to edit, named from an observation | Tide team | 10 min |
| 2 | [Try the edit on one call](02-edit-one-call.md) | Baseline and candidate with a fixed input | Tide chain | 10 min |
| 3 | [Run the full workflow](03-run-the-workflow.md) | The same edit with upstream steps, digests compared | Tide chain | 10 min |
| 4 | [Change the input, keep the edit](04-change-the-input.md) | A second input and a saved handoff with its receipt | Tide chain | 15 min |
| 5 | [Decide: keep, revise or drop](05-decide.md) | A one-page [decision record](decision-record.md) | Any | 10 min |
| 6 | [Take it to the Studio](06-studio.md) | The same ideas through the `contextplay` CLI and the browser | Slides | 20 min |

Run the plays in order the first time. Later, use them as a checklist for a real change: find, edit, replay, decide.

## Set up once

You need Git, [uv](https://docs.astral.sh/uv/), CPython 3.13 and Rust 1.89 or newer. The [version table](../start/before-you-begin.md#versions) says why each one is needed. Clone the examples repository into the directory where you keep checkouts. If a quickstart already cloned it, `cd` into that clone instead.

```sh
git clone https://github.com/contextplay-ai/contextplay-examples.git
cd contextplay-examples
```

From the root of that clone, create one environment with LangGraph and the SDK.

```sh
uv venv --python 3.13 .venv-demo
uv pip install --python .venv-demo/bin/python -r langgraph/standalone/requirements.txt contextplay==0.1.0
```

Then install the [planner](../reference/glossary.md#planner), the Rust binary that authorizes each replay before anything runs. Install it outside the repository, as the quickstarts do. The first install compiles from crates.io, which can take a few minutes. If a quickstart already installed it, run only the `export` line.

```sh
cargo install --locked contextplay-plan --version 0.1.0 --root "$HOME/.contextplay-plan"
export CONTEXTPLAY_PLANNER_EXECUTABLE="$HOME/.contextplay-plan/bin/contextplay-plan"
```

Plays 1 to 5 run every command from the root of this clone, with this environment. In a new terminal, repeat the `export` line before you replay. Play 6 has its own setup.

**Limit.** The launchers in this repository run trusted, reviewed, offline scripts only. The replay worker gives process separation, not an OS sandbox.

## License

[Apache License 2.0](../LICENSE) · [Notices](../NOTICE)
