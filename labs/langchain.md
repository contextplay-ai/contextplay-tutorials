# LangChain lab

Follow the parent agent's research tool into the child agent and back to the writer. The catalog and model are synthetic.

## Set up

From the tutorials directory, install this framework in a separate Python 3.13 environment using the pinned example requirements.

```sh
(
  cd core
  uv venv --python 3.13 .venv-langchain
  uv pip install --python .venv-langchain/bin/python -e . -r examples/langchain/requirements.txt
)
```

## Run both scopes

```sh
cd core
.venv-langchain/bin/python -m examples.langchain.api team --scope prompt --compare
.venv-langchain/bin/python -m examples.langchain.api team --scope workflow --compare
```

Read `arms.candidate` in each report.

| Scope | Steps per arm | Catalog reads | Messages staged |
| --- | --- | ---: | ---: |
| Prompt | answer | 0 | 0 |
| Workflow | research → answer | 1 | 1 |

Both candidates should answer **Today: Orbit opens at 10:30 in Hall B.** Check that their `answer_request` digests match. Compare the baseline and candidate digests to see the effect of the edit. The release digest stays fixed. No staged message is sent.

## Inspect the native path

Read `examples/langchain/team.py`. Find the middleware around model calls and the child tool. Check that the research tool result becomes writer context.

Run the `tools` lesson in workflow scope. Compare the native tool activity with the count of ContextPlay `answer` calls.

Switch the team lesson to prompt scope again. Confirm that the native runner and lookup are absent while the writer still receives the same input. For the saved-input round trip, run the [first tutorial](../README.md#1-try-one-edit-in-both-scopes).

## Verify the lab

```sh
.venv-langchain/bin/python -m examples.matrix langchain --exercise
.venv-langchain/bin/python -m examples.check langchain
```

Run these commands from `core/`. If workflow startup refuses the environment, check its Python and package versions in the matrix report. Prompt scope can still run without importing the native runtime.
