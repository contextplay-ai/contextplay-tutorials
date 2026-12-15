# LangGraph lab

Follow a compiled `StateGraph` across the research subgraph and the writer. The catalog and model are synthetic.

## Set up

Use the locked environment from the [setup guide](../README.md#set-up-the-pinned-core).

## Run both scopes

```sh
cd core
.venv/bin/python -m examples.langgraph.api team --scope prompt --compare
.venv/bin/python -m examples.langgraph.api team --scope workflow --compare
```

Read `arms.candidate` in each report.

| Scope | Steps per arm | Catalog reads | Messages staged |
| --- | --- | ---: | ---: |
| Prompt | answer | 0 | 0 |
| Workflow | research → answer | 1 | 1 |

Both candidates should answer **Today: Orbit opens at 10:30 in Hall B.** Check that their `answer_request` digests match. Compare the baseline and candidate digests to see the effect of the edit. The release digest stays fixed. No staged message is sent.

## Inspect the native path

Read `examples/langgraph/team.py`. Locate the `ToolNode`, then find the checkpoint preview. Confirm that reading the checkpoint leaves the catalog read count at one.

Run `chain` and `team` in workflow scope. Compare `paths` to locate the research subgraph and the extra tool node.

Switch the team lesson to prompt scope again. Confirm that the native runner and lookup are absent while the writer still receives the same input. For the saved-input round trip, run the [first tutorial](../README.md#1-try-one-edit-in-both-scopes).

## Verify the lab

```sh
.venv/bin/python -m examples.matrix langgraph --exercise
.venv/bin/python -m examples.check langgraph
```

Run these commands from `core/`. If workflow startup refuses the environment, check its Python and package versions in the matrix report. Prompt scope can still run without importing the native runtime.
